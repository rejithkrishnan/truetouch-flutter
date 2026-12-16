import urllib.request, urllib.parse, json

queries = [
    ('dolphin', 'dolphin mammal isolated white background'),
    ('eel', 'moray eel fish isolated white background'),
    ('blueberry', 'blueberries isolated white background'),
    ('passion_fruit', 'passion fruit isolated white background'),
    ('grapefruit', 'grapefruit isolated white background'),
    ('carrot', 'single fresh carrot isolated white background'),
    ('cucumber', 'green cucumber isolated white background'),
    ('turnip', 'turnip vegetable isolated white background'),
    ('butternut_squash', 'butternut squash isolated white background'),
    ('bagel', 'plain bagel bread isolated white background'),
    ('pasta', 'pasta bowl isolated white background'),
    ('burger', 'cheeseburger burger isolated white background'),
    ('honey', 'honey jar dipper isolated white background'),
    ('toast', 'toast slice isolated white background'),
    ('rain_boots', 'yellow rain boots isolated white background'),
    ('pajamas', 'kids pajamas pyjamas isolated white background'),
    ('sunglasses', 'sunglasses isolated white background'),
    ('overalls', 'dungarees overalls isolated white background'),
    ('bathrobe', 'bathrobe isolated white background'),
    ('book', 'closed book isolated white background'),
    ('robot_toy', 'tin toy robot isolated white background'),
    ('yoyo', 'wooden yoyo toy isolated white background'),
    ('water_gun', 'water gun toy isolated white background'),
    ('moon', 'full moon isolated black background'),
    ('star', 'star isolated white background'),
    ('firefly', 'firefly insect isolated white background'),
    ('centipede', 'centipede insect isolated white background')
]

api_key = '58507226-20b4ff0aebb06304269c72d62'
for name, q in queries:
    params = {'key': api_key, 'q': q, 'image_type': 'photo', 'safesearch': 'true', 'per_page': 3}
    url = 'https://pixabay.com/api/?' + urllib.parse.urlencode(params)
    req = urllib.request.Request(url, headers={'User-Agent': 'TrueTouchKids/1.0'})
    try:
        with urllib.request.urlopen(req) as resp:
            data = json.loads(resp.read().decode())
            hits = data.get('hits', [])
            if hits:
                print(name, '->', hits[0].get('tags'), '->', hits[0].get('webformatURL'))
            else:
                print(name, '-> NO HITS')
    except Exception as e:
        print(name, '-> Error:', e)
