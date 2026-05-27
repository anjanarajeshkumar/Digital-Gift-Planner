import urllib.request
import zlib
import base64

def get_kroki_url(text):
    compressed = zlib.compress(text.encode('utf-8'), 9)
    encoded = base64.urlsafe_b64encode(compressed).decode('utf-8')
    return "https://kroki.io/plantuml/png/" + encoded

try:
    with open('digital_gift_planner_activity_diagram.md', 'r') as f:
        content = f.read()
        
    start = content.find('@startuml')
    end = content.find('@enduml') + 8
    
    if start == -1 or end == 7:
        # If it doesn't contain markers, wrap it or use the whole thing
        puml = content
    else:
        puml = content[start:end]
        
    url = get_kroki_url(puml)
    
    req = urllib.request.Request(url, headers={'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'})
    with urllib.request.urlopen(req) as resp:
        with open('digital_gift_planner_activity_diagram.png', 'wb') as f:
            f.write(resp.read())
    print("Successfully generated digital_gift_planner_activity_diagram.png using PlantUML renderer.")
except Exception as e:
    print(f"Error: {e}")
