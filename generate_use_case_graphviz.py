import graphviz

# Create the Graphviz Digraph
dot = graphviz.Digraph('UseCaseDiagram', filename='digital_gift_planner_use_case_diagram', format='png')
dot.attr(rankdir='LR', splines='ortho')
dot.attr('node', shape='box', style='rounded')

# Actors (using simple nodes for actors or specific shapes)
dot.node('user_personal', 'Individual User\n(Personal planner)', shape='ellipse')
dot.node('user_corporate', 'Corporate / HR Manager\n(Organizational lead)', shape='ellipse')
dot.node('sys_gemini', '<<External System>>\nGemini API\n(Google Gen AI)', shape='box', style='')
dot.node('sys_ecommerce', '<<External System>>\nE-commerce\n(Amazon)', shape='box', style='')
dot.node('sys_firebase', '<<External System>>\nFirebase\n(Auth & DB)', shape='box', style='')

# System Boundary Subgraph
with dot.subgraph(name='cluster_system') as sys:
    sys.attr(label='Digital Gift Planner Mobile Application')
    sys.attr(style='dashed')
    
    # Use cases
    sys.node('uc_auth', 'Authenticate User (Login/Register)', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_profile', 'Manage Base Profile & Preferences', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_contacts', 'Manage Contacts & Occasions', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_recommendations', 'Generate Personalized Gift Ideas', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_wishlist', 'Manage Wishlist & Item Lifecycle', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_budgets', 'Track & Visualize Budgets (Charts)', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_csv', 'Import Organizational Employee CSV', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_auto_assign', 'Auto-Assign Corporate Gifts', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_teams', 'Create/Join organizational Teams', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_quiz', 'Complete Engagement Quiz', shape='ellipse', style='filled', fillcolor='lightblue')
    sys.node('uc_leaderboard', 'View Team/Corporate Leaderboard', shape='ellipse', style='filled', fillcolor='lightblue')

# Primary flows (Actors to Use Cases)
dot.edge('user_personal', 'uc_auth', dir='none')
dot.edge('user_personal', 'uc_profile', dir='none')
dot.edge('user_personal', 'uc_contacts', dir='none')
dot.edge('user_personal', 'uc_recommendations', dir='none')
dot.edge('user_personal', 'uc_wishlist', dir='none')
dot.edge('user_personal', 'uc_budgets', dir='none')
dot.edge('user_personal', 'uc_teams', dir='none')
dot.edge('user_personal', 'uc_quiz', dir='none')
dot.edge('user_personal', 'uc_leaderboard', dir='none')

dot.edge('user_corporate', 'uc_auth', dir='none')
dot.edge('user_corporate', 'uc_csv', dir='none')
dot.edge('user_corporate', 'uc_auto_assign', dir='none')
dot.edge('user_corporate', 'uc_budgets', dir='none')
dot.edge('user_corporate', 'uc_teams', dir='none')
dot.edge('user_corporate', 'uc_leaderboard', dir='none')

# Include / Extend Relationships
dot.edge('uc_auto_assign', 'uc_csv', label='<<include>>', style='dashed')
dot.edge('uc_quiz', 'uc_auth', label='<<include>>', style='dashed')
dot.edge('uc_leaderboard', 'uc_auth', label='<<include>>', style='dashed')
dot.edge('uc_recommendations', 'uc_wishlist', label='<<extend>>\n(condition: Optional add-to-list)', style='dashed')

# External Systems
dot.edge('uc_auth', 'sys_firebase', dir='none')
dot.edge('uc_wishlist', 'sys_firebase', dir='none')
dot.edge('uc_recommendations', 'sys_gemini', dir='none')
dot.edge('uc_recommendations', 'sys_ecommerce', dir='none')

import urllib.request
import json

print("Generating dot code...")
dot_code = dot.source

url = "https://quickchart.io/graphviz"
payload = {"graph": dot_code}
data = json.dumps(payload).encode('utf-8')

print("Sending request to QuickChart Graphviz API...")
req = urllib.request.Request(url, data=data, headers={
    'Content-Type': 'application/json',
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64)'
})

try:
    with urllib.request.urlopen(req) as f:
        with open('digital_gift_planner_use_case_diagram.png', 'wb') as img:
            img.write(f.read())
    print("Successfully saved 'digital_gift_planner_use_case_diagram.png'.")
except Exception as e:
    print(f"Error fetching image: {e}")

