import os
import sys
import json
import time
import urllib.request
import urllib.parse
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

if sys.stdout.encoding != 'utf-8':
    try:
        sys.stdout.reconfigure(encoding='utf-8')
    except Exception:
        pass

API_KEY = "58507226-20b4ff0aebb06304269c72d62"
REPO_ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
STAGING_DIR = os.path.join(REPO_ROOT, "assets", "modules", "board_book", "images_staging")
PORT = 8088

# Load catalog metadata from pixabay_downloader.py
from pixabay_downloader import CATALOG

RECENTLY_REPLACED_ITEMS = [
    ("sea_creatures", "dolphin", "Dolphin"),
    ("sea_creatures", "eel", "Moray Eel"),
    ("fruits", "blueberry", "Blueberry"),
    ("fruits", "passion_fruit", "Passion Fruit"),
    ("fruits", "grapefruit", "Grapefruit"),
    ("vegetables", "carrot", "Carrot"),
    ("vegetables", "cucumber", "Cucumber"),
    ("vegetables", "turnip", "Turnip"),
    ("vegetables", "butternut_squash", "Squash"),
    ("food_snacks", "bagel", "Bagel"),
    ("food_snacks", "pasta", "Pasta"),
    ("food_snacks", "burger", "Burger"),
    ("food_snacks", "honey", "Honey"),
    ("food_snacks", "toast", "Toast"),
    ("clothes_wearables", "rain_boots", "Boots"),
    ("clothes_wearables", "pajamas", "Pajamas"),
    ("clothes_wearables", "sunglasses", "Sunglasses"),
    ("clothes_wearables", "overalls", "Overalls"),
    ("clothes_wearables", "bathrobe", "Bathrobe"),
    ("around_the_house", "book", "Book"),
    ("toys_play", "robot_toy", "Toy Robot"),
    ("toys_play", "yoyo", "Yo-Yo"),
    ("toys_play", "water_gun", "Water Gun"),
    ("nature_sky", "moon", "Full Moon"),
    ("nature_sky", "star", "Starry Sky"),
    ("bugs_insects", "firefly", "Firefly"),
    ("bugs_insects", "centipede", "Centipede"),
]

def build_gallery_html():
    """Builds a beautiful, fully working interactive review gallery with proper grid tags."""
    sections_html = []
    
    # 1. Build Dedicated Recently Replaced Section (Top of Page)
    recent_cards = []
    ts = int(time.time())
    for cid, iid, iname in RECENTLY_REPLACED_ITEMS:
        img_rel = f"{cid}/{iid}.jpg"
        recent_cards.append(f"""
        <div class="card is-recent" data-cat="{cid}" data-id="{iid}" data-name="{iname}" data-status="accepted">
            <div class="img-wrap">
                <img src="{img_rel}?t={ts}" alt="{iname}" loading="lazy" />
                <div class="badge-status accepted">Accepted</div>
                <div class="badge-new-pill">✨ REPLACED</div>
            </div>
            <div class="card-body">
                <div class="card-title">{iname}</div>
                <div class="card-id">{cid} / {iid}</div>
                <input type="text" class="custom-query" placeholder="Optional custom keyword..." value="{iname}" />
                <div class="card-actions">
                    <button type="button" class="btn btn-reject" onclick="toggleStatus('{cid}', '{iid}')">
                        Reject Image
                    </button>
                </div>
            </div>
        </div>
        """)
        
    sections_html.append(f"""
    <section class="category-block recently-replaced-section" id="section-recent">
        <div class="recently-replaced-header">
            <div>
                <h2>✨ Recently Replaced Images <span class="badge-recent-count">{len(recent_cards)} Items</span></h2>
                <p style="color: #047857; font-size: 14px; margin-top: 6px;">Directly verify these 27 newly fetched photos without scrolling through the other 273 images!</p>
            </div>
        </div>
        <div class="category-grid">
            {''.join(recent_cards)}
        </div>
    </section>
    """)
    
    # 2. Build Category Sections
    for cat in CATALOG:
        cid = cat["id"]
        cname = cat["name"]
        cat_dir = os.path.join(STAGING_DIR, cid)
        
        cards_html = []
        for item in cat["items"]:
            iid = item["id"]
            iname = item["name"]
            img_rel = f"{cid}/{iid}.jpg"
            img_path = os.path.join(cat_dir, f"{iid}.jpg")
            exists = os.path.exists(img_path)
            
            cards_html.append(f"""
            <div class="card" id="card-{cid}-{iid}" data-cat="{cid}" data-id="{iid}" data-name="{iname}" data-status="accepted">
                <div class="img-wrap">
                    <img id="img-{cid}-{iid}" src="{img_rel}?t={ts}" alt="{iname}" loading="lazy" />
                    <div class="badge-status accepted" id="badge-{cid}-{iid}">Accepted</div>
                </div>
                <div class="card-body">
                    <div class="card-title">{iname}</div>
                    <div class="card-id">{iid}</div>
                    <div class="query-hint">Query: <span>{item.get('q', iname)}</span></div>
                    <input type="text" class="custom-query" id="query-{cid}-{iid}" placeholder="Optional custom keyword..." value="{item.get('q', iname)}" />
                    <div class="card-actions">
                        <button type="button" class="btn btn-reject" onclick="toggleStatus('{cid}', '{iid}')" id="btn-{cid}-{iid}">
                            Reject Image
                        </button>
                    </div>
                </div>
            </div>
            """)
            
        sections_html.append(f"""
        <section class="category-block" id="cat-{cid}">
            <div class="category-header">
                <h2>{cname} <span class="badge">{cid}</span></h2>
                <div class="cat-counter" id="count-{cid}">{len(cards_html)} items</div>
            </div>
            <div class="category-grid">
                {''.join(cards_html)}
            </div>
        </section>
        """)

    full_html = f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>🧸 TrueTouch - Photo Review & Verification</title>
    <style>
        :root {{
            --primary: #4F46E5;
            --success: #10B981;
            --danger: #EF4444;
            --bg: #F8FAFC;
            --card-bg: #FFFFFF;
            --text-main: #1E293B;
            --text-muted: #64748B;
        }}
        * {{ box-sizing: border-box; margin: 0; padding: 0; font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, sans-serif; }}
        body {{ background: var(--bg); color: var(--text-main); padding-bottom: 120px; }}
        
        /* Sticky Top Header */
        header.top-nav {{
            position: sticky;
            top: 0;
            z-index: 100;
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(8px);
            border-bottom: 1px solid #E2E8F0;
            padding: 14px 28px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 2px 10px rgba(0,0,0,0.04);
        }}
        .brand {{ display: flex; align-items: center; gap: 10px; }}
        .brand h1 {{ font-size: 20px; font-weight: 800; color: #1E293B; }}
        .stats-pill {{ display: flex; gap: 12px; align-items: center; font-size: 14px; font-weight: 600; }}
        .stat-accepted {{ color: #059669; background: #ECFDF5; padding: 6px 14px; border-radius: 20px; border: 1px solid #A7F3D0; }}
        .stat-rejected {{ color: #DC2626; background: #FEF2F2; padding: 6px 14px; border-radius: 20px; border: 1px solid #FECACA; }}
        
        .filter-nav {{ display: flex; gap: 8px; }}
        .btn-filter {{ padding: 6px 14px; border-radius: 8px; border: 1px solid #CBD5E1; background: #FFF; cursor: pointer; font-size: 13px; font-weight: 600; }}
        .btn-filter.active {{ background: #1E293B; color: #FFF; border-color: #1E293B; }}

        /* Main Container */
        .container {{ max-width: 1500px; margin: 0 auto; padding: 24px; }}
        
        /* Category Block */
        .category-block {{ margin-bottom: 48px; }}
        .category-header {{
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-bottom: 12px;
            margin-bottom: 20px;
            border-bottom: 2px solid #E2E8F0;
        }}
        .category-header h2 {{ font-size: 24px; font-weight: 700; color: #334155; display: flex; align-items: center; gap: 12px; }}
        .badge {{ font-size: 13px; background: #EEF2FF; color: var(--primary); padding: 4px 10px; border-radius: 8px; font-weight: 600; }}
        .cat-counter {{ font-size: 14px; color: var(--text-muted); font-weight: 500; }}
        
        /* Category Grid */
        .category-grid {{
            display: grid;
            grid-template-columns: repeat(auto-fill, minmax(220px, 1fr));
            gap: 20px;
        }}
        
        /* Card */
        .card {{
            background: var(--card-bg);
            border-radius: 16px;
            overflow: hidden;
            border: 2px solid #E2E8F0;
            box-shadow: 0 4px 12px rgba(0,0,0,0.03);
            display: flex;
            flex-direction: column;
            transition: all 0.2s ease;
        }}
        .card:hover {{ transform: translateY(-3px); box-shadow: 0 8px 24px rgba(0,0,0,0.08); }}
        .card.is-rejected {{ border-color: var(--danger); background: #FFF5F5; }}
        
        .img-wrap {{
            position: relative;
            width: 100%;
            height: 190px;
            background: #F1F5F9;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
        }}
        .img-wrap img {{
            width: 100%;
            height: 100%;
            object-fit: cover;
            transition: transform 0.3s;
        }}
        .card:hover .img-wrap img {{ transform: scale(1.04); }}
        
        .badge-status {{
            position: absolute;
            top: 10px;
            right: 10px;
            padding: 4px 10px;
            border-radius: 12px;
            font-size: 11px;
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }}
        .badge-status.accepted {{ background: #10B981; color: #FFF; }}
        .badge-status.rejected {{ background: #EF4444; color: #FFF; }}
        
        .card-body {{ padding: 14px; display: flex; flex-direction: column; gap: 8px; flex: 1; }}
        .card-title {{ font-size: 17px; font-weight: 700; color: #0F172A; }}
        .card-id {{ font-size: 12px; color: #94A3B8; font-family: monospace; }}
        .query-hint {{ font-size: 11px; color: #64748B; white-space: nowrap; overflow: hidden; text-overflow: ellipsis; }}
        .query-hint span {{ font-weight: 600; color: #334155; }}
        
        .custom-query {{
            width: 100%;
            padding: 6px 10px;
            border: 1px solid #CBD5E1;
            border-radius: 6px;
            font-size: 12px;
            margin-top: 4px;
            outline: none;
        }}
        .custom-query:focus {{ border-color: var(--primary); }}
        
        .card-actions {{ margin-top: auto; padding-top: 6px; }}
        .btn {{
            width: 100%;
            padding: 8px 12px;
            border-radius: 8px;
            border: none;
            font-size: 13px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.15s;
        }}
        .btn-reject {{ background: #FEE2E2; color: #DC2626; }}
        .btn-reject:hover {{ background: #FCA5A5; }}
        .btn-accept {{ background: #DCFCE7; color: #16A34A; }}
        .btn-accept:hover {{ background: #86EFAC; }}

        /* Sticky Bottom Action Bar */
        .bottom-bar {{
            position: fixed;
            bottom: 0;
            left: 0;
            right: 0;
            background: #1E293B;
            color: #FFF;
            padding: 16px 32px;
            display: flex;
            align-items: center;
            justify-content: space-between;
            box-shadow: 0 -4px 20px rgba(0,0,0,0.15);
            z-index: 1000;
        }}
        .bar-info h3 {{ font-size: 16px; margin-bottom: 2px; }}
        .bar-info p {{ font-size: 13px; color: #94A3B8; }}
        .bar-actions {{ display: flex; gap: 14px; align-items: center; }}
        
        .btn-action {{
            padding: 10px 22px;
            border-radius: 10px;
            font-size: 14px;
            font-weight: 700;
            border: none;
            cursor: pointer;
            transition: transform 0.1s, opacity 0.2s;
        }}
        .btn-action:hover {{ opacity: 0.92; }}
        .btn-action:active {{ transform: scale(0.97); }}
        .btn-refetch {{ background: #EF4444; color: #FFF; }}
        .btn-export {{ background: #3B82F6; color: #FFF; }}
        .btn-proceed {{ background: #10B981; color: #FFF; }}
        
        /* Recently Replaced Dedicated Section */
        .recently-replaced-section {{
            background: linear-gradient(135deg, #ECFDF5 0%, #F0FDF4 100%);
            border: 2px solid #6EE7B7;
            border-radius: 20px;
            padding: 24px;
            margin-bottom: 48px;
            box-shadow: 0 10px 30px rgba(16, 185, 129, 0.08);
        }}
        .recently-replaced-header {{
            display: flex;
            align-items: center;
            justify-content: space-between;
            padding-bottom: 16px;
            margin-bottom: 24px;
            border-bottom: 2px solid #A7F3D0;
        }}
        .recently-replaced-header h2 {{
            font-size: 24px;
            font-weight: 800;
            color: #065F46;
            display: flex;
            align-items: center;
            gap: 12px;
        }}
        .badge-recent-count {{
            background: #059669;
            color: white;
            font-size: 13px;
            font-weight: 700;
            padding: 5px 14px;
            border-radius: 20px;
            box-shadow: 0 2px 8px rgba(5, 150, 105, 0.25);
        }}
        .badge-new-pill {{
            position: absolute;
            top: 10px;
            left: 10px;
            background: #059669;
            color: white;
            font-size: 11px;
            font-weight: 800;
            padding: 3px 8px;
            border-radius: 6px;
            box-shadow: 0 2px 6px rgba(0,0,0,0.25);
            letter-spacing: 0.5px;
        }}
        .card.is-recent {{
            border: 2px solid #34D399;
            box-shadow: 0 6px 18px rgba(16, 185, 129, 0.15);
        }}

        /* Modal */
        .modal-bg {{
            display: none;
            position: fixed;
            top:0; left:0; right:0; bottom:0;
            background: rgba(0,0,0,0.6);
            backdrop-filter: blur(4px);
            z-index: 2000;
            align-items: center;
            justify-content: center;
        }}
        .modal {{
            background: #FFF;
            padding: 24px;
            border-radius: 16px;
            max-width: 600px;
            width: 90%;
            max-height: 80vh;
            display: flex;
            flex-direction: column;
            gap: 16px;
        }}
        .modal textarea {{
            width: 100%;
            height: 250px;
            padding: 12px;
            font-family: monospace;
            font-size: 12px;
            border: 1px solid #CBD5E1;
            border-radius: 8px;
            resize: none;
        }}
    </style>
</head>
<body>

    <header class="top-nav">
        <div class="brand">
            <span style="font-size: 26px;">🧸</span>
            <div>
                <h1>TrueTouch - Verification Gallery</h1>
            </div>
        </div>
        
        <div class="stats-pill">
            <div class="stat-accepted" id="total-accepted">Accepted: 300</div>
            <div class="stat-rejected" id="total-rejected">Rejected: 0</div>
        </div>

        <div class="filter-nav">
            <button class="btn-filter" id="btn-filter-recent" onclick="setFilter('recent', this)" style="background: #ECFDF5; color: #047857; border-color: #6EE7B7; font-weight: 700;">⚡ Recently Replaced (27)</button>
            <button class="btn-filter active" onclick="setFilter('all', this)">All (300)</button>
            <button class="btn-filter" onclick="setFilter('accepted', this)">Accepted Only (<span id="btn-count-acc">300</span>)</button>
            <button class="btn-filter" onclick="setFilter('rejected', this)">Rejected Only (<span id="btn-count-rej">0</span>)</button>
        </div>
    </header>

    <div class="container">
        {''.join(sections_html)}
    </div>

    <div class="bottom-bar">
        <div class="bar-info">
            <h3 id="bar-title">Reviewing 300 Images</h3>
            <p>Reject any unsatisfactory images. Type custom keywords if you want a specific photo.</p>
        </div>
        <div class="bar-actions">
            <button class="btn-action btn-export" onclick="exportRejectedList()">📋 Copy Rejected IDs</button>
            <button class="btn-action btn-refetch" id="btn-do-refetch" onclick="refetchRejected()" style="display: none;">
                ⚡ Refetch Rejected Images
            </button>
            <button class="btn-action btn-proceed" onclick="proceedToFinalStep()">
                ✨ All Good! Crop & Convert to WebP
            </button>
        </div>
    </div>

    <div class="modal-bg" id="modal-box">
        <div class="modal">
            <h3 id="modal-title">Rejected Images List</h3>
            <textarea id="modal-content" readonly></textarea>
            <div style="display: flex; justify-content: flex-end; gap: 10px;">
                <button class="btn btn-filter" onclick="closeModal()">Close</button>
                <button class="btn btn-action btn-proceed" onclick="copyModalContent()">Copy to Clipboard</button>
            </div>
        </div>
    </div>

    <script>
        let rejectedItems = new Map();
        const recentlyReplacedKeys = new Set({json.dumps([f"{c}/{i}" for c, i, _ in RECENTLY_REPLACED_ITEMS])});

        // Restore state from localStorage if exists, but clear recently replaced items so they show Accepted
        try {{
            const saved = localStorage.getItem('trutouch_rejected');
            if (saved) {{
                let list = JSON.parse(saved);
                list = list.filter(item => !recentlyReplacedKeys.has(item.key));
                localStorage.setItem('trutouch_rejected', JSON.stringify(list));
                list.forEach(item => {{
                    rejectedItems.set(item.key, item);
                    markCardRejected(item.cid, item.iid);
                }});
                updateStats();
            }}
        }} catch(e) {{}}

        function toggleStatus(cid, iid) {{
            const key = cid + '/' + iid;
            const card = document.querySelector(`.card[data-cat="${{cid}}"][data-id="${{iid}}"]`);
            const queryInput = card ? card.querySelector('.custom-query') : null;
            
            if (rejectedItems.has(key)) {{
                // Was rejected -> set to accepted
                rejectedItems.delete(key);
                markCardAccepted(cid, iid);
            }} else {{
                // Was accepted -> set to rejected
                const name = card ? card.getAttribute('data-name') : iid;
                const customQ = queryInput ? queryInput.value.trim() : '';
                rejectedItems.set(key, {{ key: key, cid: cid, iid: iid, name: name, q: customQ }});
                markCardRejected(cid, iid);
            }}
            saveState();
            updateStats();
        }}

        function markCardRejected(cid, iid) {{
            document.querySelectorAll(`.card[data-cat="${{cid}}"][data-id="${{iid}}"]`).forEach(card => {{
                card.classList.add('is-rejected');
                card.setAttribute('data-status', 'rejected');
                const badge = card.querySelector('.badge-status');
                if (badge) {{
                    badge.className = 'badge-status rejected';
                    badge.innerText = 'REJECTED';
                }}
                const btn = card.querySelector('.btn');
                if (btn) {{
                    btn.className = 'btn btn-accept';
                    btn.innerText = 'Undo (Accept)';
                }}
            }});
        }}

        function markCardAccepted(cid, iid) {{
            document.querySelectorAll(`.card[data-cat="${{cid}}"][data-id="${{iid}}"]`).forEach(card => {{
                card.classList.remove('is-rejected');
                card.setAttribute('data-status', 'accepted');
                const badge = card.querySelector('.badge-status');
                if (badge) {{
                    badge.className = 'badge-status accepted';
                    badge.innerText = 'ACCEPTED';
                }}
                const btn = card.querySelector('.btn');
                if (btn) {{
                    btn.className = 'btn btn-reject';
                    btn.innerText = 'Reject Image';
                }}
            }});
        }}

        function saveState() {{
            const arr = Array.from(rejectedItems.values());
            localStorage.setItem('trutouch_rejected', JSON.stringify(arr));
        }}

        function updateStats() {{
            const rejCount = rejectedItems.size;
            const accCount = 300 - rejCount;
            document.getElementById('total-accepted').innerText = 'Accepted: ' + accCount;
            document.getElementById('total-rejected').innerText = 'Rejected: ' + rejCount;
            document.getElementById('btn-count-acc').innerText = accCount;
            document.getElementById('btn-count-rej').innerText = rejCount;
            
            const refetchBtn = document.getElementById('btn-do-refetch');
            if (rejCount > 0) {{
                refetchBtn.style.display = 'inline-block';
                refetchBtn.innerText = '⚡ Refetch ' + rejCount + ' Rejected';
                document.getElementById('bar-title').innerText = rejCount + ' Images Marked for Refetching';
            }} else {{
                refetchBtn.style.display = 'none';
                document.getElementById('bar-title').innerText = 'All 300 Images Accepted!';
            }}
        }}

        function setFilter(type, btn) {{
            document.querySelectorAll('.btn-filter').forEach(b => b.classList.remove('active'));
            btn.classList.add('active');
            
            const recentSec = document.getElementById('section-recent');
            const catBlocks = document.querySelectorAll('.category-block:not(#section-recent)');
            
            if (type === 'recent') {{
                if (recentSec) {{
                    recentSec.style.display = 'block';
                    recentSec.scrollIntoView({{ behavior: 'smooth' }});
                }}
                catBlocks.forEach(b => b.style.display = 'none');
                return;
            }}
            
            if (recentSec) recentSec.style.display = 'block';
            catBlocks.forEach(b => b.style.display = 'block');
            
            const cards = document.querySelectorAll('.card');
            cards.forEach(c => {{
                if (type === 'all') {{
                    c.style.display = 'flex';
                }} else if (type === 'accepted') {{
                    c.style.display = !c.classList.contains('is-rejected') ? 'flex' : 'none';
                }} else if (type === 'rejected') {{
                    c.style.display = c.classList.contains('is-rejected') ? 'flex' : 'none';
                }}
            }});
            if (type === 'accepted' || type === 'rejected') {{
                document.querySelectorAll('.category-block').forEach(b => {{
                    const hasVisible = Array.from(b.querySelectorAll('.card')).some(c => c.style.display !== 'none');
                    b.style.display = hasVisible ? 'block' : 'none';
                }});
            }}
        }}

        async function refetchRejected() {{
            if (rejectedItems.size === 0) return;
            const refetchBtn = document.getElementById('btn-do-refetch');
            refetchBtn.disabled = true;
            refetchBtn.innerText = '⏳ Refetching from Pixabay...';
            
            // Collect updated custom queries
            const payload = [];
            rejectedItems.forEach((val, key) => {{
                const qInput = document.getElementById('query-' + val.cid + '-' + val.iid);
                payload.push({{
                    cid: val.cid,
                    iid: val.iid,
                    name: val.name,
                    q: qInput ? qInput.value.trim() : val.q
                }});
            }});

            try {{
                const resp = await fetch('/api/refetch', {{
                    method: 'POST',
                    headers: {{ 'Content-Type': 'application/json' }},
                    body: JSON.stringify(payload)
                }});
                const data = await resp.json();
                
                // Update images live
                data.results.forEach(res => {{
                    if (res.success) {{
                        const img = document.getElementById('img-' + res.cid + '-' + res.iid);
                        if (img) img.src = res.cid + '/' + res.iid + '.jpg?t=' + Date.now();
                        rejectedItems.delete(res.cid + '/' + res.iid);
                        markCardAccepted(res.cid, res.iid);
                    }}
                }});
                saveState();
                updateStats();
                alert('✨ Successfully refetched ' + data.results.length + ' images!');
            }} catch(err) {{
                alert('Refetch request error: ' + err);
            }} finally {{
                refetchBtn.disabled = false;
                updateStats();
            }}
        }}

        function exportRejectedList() {{
            const list = Array.from(rejectedItems.values());
            const text = JSON.stringify(list, null, 2);
            document.getElementById('modal-content').value = text;
            document.getElementById('modal-box').style.display = 'flex';
        }}

        function closeModal() {{
            document.getElementById('modal-box').style.display = 'none';
        }}

        function copyModalContent() {{
            const ta = document.getElementById('modal-content');
            ta.select();
            document.execCommand('copy');
            alert('Copied rejected list to clipboard!');
            closeModal();
        }}

        function proceedToFinalStep() {{
            if (rejectedItems.size > 0) {{
                if (!confirm('You still have ' + rejectedItems.size + ' images marked as rejected. Do you want to proceed with cropping and converting all accepted images?')) {{
                    return;
                }}
            }}
            alert('Great! Return to the AI assistant chat and say "PROCEED TO CONVERT" to generate the final 640x640 WebP files and integrate them into TrueTouch!');
        }}
    </script>
</body>
</html>
"""
    gallery_path = os.path.join(STAGING_DIR, "gallery.html")
    with open(gallery_path, "w", encoding="utf-8") as f:
        f.write(full_html)
    print(f"Updated gallery at: {gallery_path}")

class ReviewHTTPHandler(SimpleHTTPRequestHandler):
    def __init__(self, *args, **kwargs):
        super().__init__(*args, directory=STAGING_DIR, **kwargs)

    def do_POST(self):
        if self.path == '/api/refetch':
            content_length = int(self.headers.get('Content-Length', 0))
            post_body = self.rfile.read(content_length)
            items_to_refetch = json.loads(post_body.decode('utf-8'))
            
            print(f"\n⚡ Received refetch request for {len(items_to_refetch)} items...")
            results = []
            
            for it in items_to_refetch:
                cid = it['cid']
                iid = it['iid']
                query = it['q']
                out_path = os.path.join(STAGING_DIR, cid, f"{iid}.jpg")
                
                print(f"  🔍 Refetching {cid}/{iid} with query: '{query}'...")
                
                # Call Pixabay with page=2 or fresh query
                params = {
                    "key": API_KEY,
                    "q": query,
                    "image_type": "photo",
                    "safesearch": "true",
                    "per_page": 10
                }
                url = "https://pixabay.com/api/?" + urllib.parse.urlencode(params)
                req = urllib.request.Request(url, headers={"User-Agent": "TrueTouchKids/1.0"})
                
                try:
                    with urllib.request.urlopen(req, timeout=12) as resp:
                        data = json.loads(resp.read().decode('utf-8'))
                        hits = data.get("hits", [])
                        if len(hits) > 1:
                            # Pick 2nd hit if available to give a fresh alternative
                            top = hits[1]
                        elif hits:
                            top = hits[0]
                        else:
                            top = None
                            
                        if top:
                            img_url = top.get("webformatURL") or top.get("largeImageURL")
                            img_req = urllib.request.Request(img_url, headers={"User-Agent": "TrueTouchKids/1.0"})
                            with urllib.request.urlopen(img_req, timeout=15) as r, open(out_path, "wb") as f:
                                f.write(r.read())
                            print(f"    ✅ Replaced {iid}.jpg ({top.get('tags', '')[:30]})")
                            results.append({"cid": cid, "iid": iid, "success": True})
                        else:
                            print(f"    ❌ No hits found for '{query}'")
                            results.append({"cid": cid, "iid": iid, "success": False})
                except Exception as e:
                    print(f"    ❌ Error refetching {iid}: {e}")
                    results.append({"cid": cid, "iid": iid, "success": False, "error": str(e)})
                    
                time.sleep(0.65)
                
            self.send_response(200)
            self.send_header('Content-Type', 'application/json')
            self.end_headers()
            self.wfile.write(json.dumps({"results": results}).encode('utf-8'))
            return

        super().do_POST()

def run_server():
    build_gallery_html()
    server_address = ('', PORT)
    httpd = ThreadingHTTPServer(server_address, ReviewHTTPHandler)
    print(f"\n🚀 Interactive Review Server running at: http://localhost:{PORT}/gallery.html")
    httpd.serve_forever()

if __name__ == "__main__":
    run_server()
