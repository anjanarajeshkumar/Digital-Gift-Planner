import urllib.request
import urllib.parse
import base64
import zlib

KROKI_URL = "https://kroki.io/graphviz/png"

# Read the generated dot file
try:
    with open('digital_gift_planner_use_case_diagram', 'r') as f:
        dot_code = f.read()
except FileNotFoundError:
    print("DOT file not found. Generating minimal dot code...")
    dot_code = "digraph G { error [label=\"Failed to read DOT file\"] }"

# Kroki requires base64 encoded, zlib compressed payload
compressed = zlib.compress(dot_code.encode('utf-8'), 9)
payload = base64.urlsafe_b64encode(compressed).decode('utf-8')

req_url = f"{KROKI_URL}/{payload}"

print("Downloading rendered PNG from Kroki...")
try:
    req = urllib.request.Request(req_url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    with urllib.request.urlopen(req) as response, open('digital_gift_planner_use_case_diagram.png', 'wb') as out_file:
        data = response.read()
        out_file.write(data)
    print("Successfully saved diagram to 'digital_gift_planner_use_case_diagram.png'.")
except Exception as e:
    print(f"Failed to fetch image: {e}")
