"""Automated RunPod RTX 4090 pipeline over HTTPS (JupyterLab proxy on port 8888).

No SSH port 22 needed. Requires `runpod`, `requests`, `websocket-client`.
Usage:
    python -u python_scripts/runpod/runpod_auto_pipeline.py
"""
import argparse
import base64
import json
import os
import subprocess
import sys
import time
import urllib.parse
import requests
import runpod
import websocket

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
CATALOG_FILE = os.path.join(SCRIPT_DIR, "runpod_catalog.json")
GEN_SCRIPT = os.path.join(SCRIPT_DIR, "runpod_flux_gen.py")
IMPORT_SCRIPT = os.path.join(SCRIPT_DIR, "import_generated_assets.py")
API_KEY_FILE = os.path.join(SCRIPT_DIR, "api.key")
LOCAL_ZIP = os.path.join(SCRIPT_DIR, "generated_board_book.zip")
JUPYTER_PW = "trutouch_runpod_2026"


def resolve_api_key(cli_key: str) -> str:
    if cli_key:
        return cli_key.strip()
    env_key = os.environ.get("RUNPOD_API_KEY", "").strip()
    if env_key:
        return env_key
    if os.path.exists(API_KEY_FILE):
        with open(API_KEY_FILE, "r", encoding="utf-8") as f:
            return f.read().strip()
    return ""


def wait_for_jupyter(pod_id: str, timeout_sec: int = 180) -> str:
    base_url = f"https://{pod_id}-8888.proxy.runpod.net"
    deadline = time.time() + timeout_sec
    while time.time() < deadline:
        pod = runpod.get_pod(pod_id)
        if pod and pod.get("runtime"):
            try:
                r = requests.get(f"{base_url}/api", timeout=8)
                if r.status_code in (200, 401, 403):
                    return base_url
            except Exception:
                pass
        print("  Waiting for pod runtime & JupyterLab HTTPS...", flush=True)
        time.sleep(8)
    raise TimeoutError("Timed out waiting for JupyterLab HTTPS")


def jupyter_login(base_url: str) -> requests.Session:
    for attempt in range(6):
        sess = requests.Session()
        r = sess.get(f"{base_url}/login", timeout=15)
        if r.status_code in (404, 502, 503) and attempt < 5:
            time.sleep(4)
            continue
        r.raise_for_status()
        xsrf = sess.cookies.get("_xsrf", "")
        r2 = sess.post(
            f"{base_url}/login",
            data={"_xsrf": xsrf, "password": JUPYTER_PW},
            allow_redirects=True,
            timeout=15,
        )
        if r2.status_code in (404, 502, 503) and attempt < 5:
            time.sleep(4)
            continue
        r2.raise_for_status()
        xsrf = sess.cookies.get("_xsrf", xsrf)
        if xsrf:
            sess.headers["X-XSRFToken"] = xsrf
        return sess
    raise RuntimeError("Failed to log in to JupyterLab")


def upload_file(sess: requests.Session, base_url: str, local_path: str, remote_rel: str):
    with open(local_path, "rb") as f:
        b64 = base64.b64encode(f.read()).decode("ascii")
    for attempt in range(6):
        r = sess.put(
            f"{base_url}/api/contents/{remote_rel}",
            json={"type": "file", "format": "base64", "content": b64},
            timeout=60,
        )
        if r.status_code in (404, 502, 503) and attempt < 5:
            time.sleep(3)
            continue
        r.raise_for_status()
        break
    print(f"Uploaded {os.path.basename(local_path)} -> {remote_rel}", flush=True)


def run_via_terminal(sess: requests.Session, base_url: str, cmd: str, timeout_sec: int = 1800):
    r = sess.post(f"{base_url}/api/terminals", timeout=15)
    r.raise_for_status()
    term_name = r.json()["name"]
    ws_url = base_url.replace("https://", "wss://") + f"/terminals/websocket/{term_name}"
    cookie_header = "; ".join(f"{k}={v}" for k, v in sess.cookies.items())
    ws = websocket.create_connection(
        ws_url,
        header=[f"Cookie: {cookie_header}", f"Origin: {base_url}"],
        timeout=30,
    )
    try:
        full_cmd = f"{cmd}\n"
        ws.send(json.dumps(["stdin", full_cmd]))
        deadline = time.time() + timeout_sec
        buf = ""
        while time.time() < deadline:
            ws.settimeout(15)
            try:
                msg = ws.recv()
                data = json.loads(msg)
                if data[0] == "stdout":
                    chunk = data[1]
                    sys.stdout.write(chunk)
                    sys.stdout.flush()
                    buf += chunk
                    if "__TRUTOUCH_DONE__" in buf:
                        return
                    if "__TRUTOUCH_FAIL__" in buf:
                        raise RuntimeError("Remote command failed")
            except websocket.WebSocketTimeoutException:
                # Poll marker file in case output was buffered
                chk = sess.get(f"{base_url}/api/contents/.done", timeout=10)
                if chk.status_code == 200:
                    return
                chk_fail = sess.get(f"{base_url}/api/contents/.fail", timeout=10)
                if chk_fail.status_code == 200:
                    raise RuntimeError("Remote command failed (.fail marker found)")
        raise TimeoutError("Timed out waiting for remote generation")
    finally:
        ws.close()


def download_file(sess: requests.Session, base_url: str, remote_rel: str, local_path: str):
    url = f"{base_url}/files/{urllib.parse.quote(remote_rel)}"
    with sess.get(url, stream=True, timeout=120) as r:
        r.raise_for_status()
        with open(local_path, "wb") as f:
            for chunk in r.iter_content(chunk_size=1024 * 256):
                if chunk:
                    f.write(chunk)
    mb = os.path.getsize(local_path) / (1024 * 1024)
    print(f"Downloaded {local_path} ({mb:.1f} MB)", flush=True)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--api-key", default="")
    parser.add_argument("--gpu", default="")
    parser.add_argument("--cloud", default="ALL", choices=["COMMUNITY", "SECURE", "ALL"])
    args = parser.parse_args()

    api_key = resolve_api_key(args.api_key)
    if not api_key:
        print("Error: RUNPOD_API_KEY is not set and api.key was not found.")
        sys.exit(1)

    runpod.api_key = api_key
    candidates = (
        [(args.gpu, args.cloud)]
        if args.gpu
        else [
            ("NVIDIA L40S", "SECURE"),
            ("NVIDIA L40", "SECURE"),
            ("NVIDIA RTX A6000", "SECURE"),
            ("NVIDIA L40S", "ALL"),
        ]
    )

    pod_id = None
    try:
        base_url = None
        for gpu_id, cloud_type in candidates:
            try:
                pod = runpod.create_pod(
                    name="trutouch-flux-200",
                    image_name="runpod/pytorch:2.8.0-py3.11-cuda12.8.1-cudnn-devel-ubuntu22.04",
                    gpu_type_id=gpu_id,
                    cloud_type=cloud_type,
                    start_ssh=False,
                    gpu_count=1,
                    volume_in_gb=0,
                    container_disk_in_gb=45,
                    min_vcpu_count=4,
                    min_memory_in_gb=24,
                    ports="8888/http",
                    env={"JUPYTER_PASSWORD": JUPYTER_PW},
                )
                pod_id = pod["id"]
                print(f"Created pod {pod_id} ({gpu_id}, {cloud_type})", flush=True)
                base_url = wait_for_jupyter(pod_id, timeout_sec=180)
                break
            except Exception as e:
                print(f"  Candidate ({gpu_id}, {cloud_type}) failed: {e}", flush=True)
                if pod_id:
                    try:
                        runpod.terminate_pod(pod_id)
                        print(f"  Terminated failed pod {pod_id}.", flush=True)
                    except Exception:
                        pass
                    pod_id = None
        if not base_url:
            raise RuntimeError("No GPU candidate succeeded in booting JupyterLab.")

        print(f"JupyterLab ready at {base_url}", flush=True)
        sess = jupyter_login(base_url)

        # JupyterLab root in runpod/pytorch is /workspace
        # Filter out items already saved in partial_out/
        partial_dir = os.path.join(SCRIPT_DIR, "partial_out")
        upload_catalog = CATALOG_FILE
        if os.path.isdir(partial_dir):
            with open(CATALOG_FILE, "r", encoding="utf-8") as f:
                all_items = json.load(f)
            remaining = [
                it for it in all_items
                if not os.path.exists(os.path.join(partial_dir, it["cid"], f"{it['iid']}.webp"))
            ]
            if len(remaining) < len(all_items):
                rem_path = os.path.join(SCRIPT_DIR, "runpod_catalog_remaining.json")
                with open(rem_path, "w", encoding="utf-8") as f:
                    json.dump(remaining, f, indent=2, ensure_ascii=False)
                upload_catalog = rem_path
                print(f"Filtered catalog: {len(remaining)} remaining (skipping {len(all_items)-len(remaining)} in partial_out)", flush=True)

        upload_file(sess, base_url, upload_catalog, "runpod_catalog.json")
        upload_file(sess, base_url, GEN_SCRIPT, "runpod_flux_gen.py")

        remote_cmd = (
            'WORK_DIR="$(dirname "$(find / -maxdepth 3 -name runpod_flux_gen.py 2>/dev/null | head -n1)")" && '
            'cd "$WORK_DIR" && rm -f .done .fail && '
            '(python -c "import torch; assert torch.cuda.is_available(), \'NO_CUDA\'" && '
            "pip install -q diffusers transformers accelerate sentencepiece protobuf pillow && "
            "python -u runpod_flux_gen.py && touch .done && echo __TRUTOUCH_''DONE__) || "
            "(touch .fail && echo __TRUTOUCH_''FAIL__)"
        )
        run_via_terminal(sess, base_url, remote_cmd, timeout_sec=1800)
        download_file(sess, base_url, "generated_board_book.zip", LOCAL_ZIP)
    finally:
        if pod_id:
            try:
                runpod.terminate_pod(pod_id)
                print(f"Terminated pod {pod_id}.", flush=True)
            except Exception as e:
                print(f"WARNING: Failed to terminate pod {pod_id}: {e}", flush=True)

    subprocess.run([sys.executable, IMPORT_SCRIPT, LOCAL_ZIP], check=True)
    print("All 200 images generated, downloaded, imported, and pod terminated!", flush=True)


if __name__ == "__main__":
    main()
