# Digital Gift Planner (DGP) Use Case Diagram

*Note: The Python `diagramee` package provided in the script appears to be hallucinated or extremely obscure. Below is the equivalent Use Case Diagram implemented in PlantUML, which is an industry-standard way to write diagram-as-code and is supported by many markdown tools.*

```plantuml
@startuml
left to right direction
skinparam packageStyle rectangle

actor "Individual User\n(Personal planner)" as user_personal
actor "Corporate / HR Manager\n(Organizational lead)" as user_corporate

actor "Gemini API\n(Google Gen AI)" as sys_gemini << External >>
actor "E-commerce\n(Amazon)" as sys_ecommerce << External >>
actor "Firebase\n(Auth & DB)" as sys_firebase << External >>

rectangle "Digital Gift Planner Mobile Application" {
  usecase "Authenticate User (Login/Register)" as uc_auth
  usecase "Manage Base Profile & Preferences" as uc_profile
  usecase "Manage Contacts & Occasions" as uc_contacts
  usecase "Generate Personalized Gift Ideas" as uc_recommendations
  usecase "Manage Wishlist & Item Lifecycle" as uc_wishlist
  usecase "Track & Visualize Budgets (Charts)" as uc_budgets
  usecase "Import Organizational Employee CSV" as uc_csv
  usecase "Auto-Assign Corporate Gifts" as uc_auto_assign
  usecase "Create/Join organizational Teams" as uc_teams
  usecase "Complete Engagement Quiz" as uc_quiz
  usecase "View Team/Corporate Leaderboard" as uc_leaderboard
}

user_personal -- uc_auth
user_personal -- uc_profile
user_personal -- uc_contacts
user_personal -- uc_recommendations
user_personal -- uc_wishlist
user_personal -- uc_budgets
user_personal -- uc_teams
user_personal -- uc_quiz
user_personal -- uc_leaderboard

user_corporate -- uc_auth
user_corporate -- uc_csv
user_corporate -- uc_auto_assign
user_corporate -- uc_budgets
user_corporate -- uc_teams
user_corporate -- uc_leaderboard

uc_auto_assign .> uc_csv : <<include>>
uc_quiz .> uc_auth : <<include>>
uc_leaderboard .> uc_auth : <<include>>
uc_recommendations <. uc_wishlist : <<extend>>\n(condition: Optional add-to-list)

uc_auth -- sys_firebase
uc_wishlist -- sys_firebase
uc_recommendations -- sys_gemini
uc_recommendations -- sys_ecommerce
@enduml
```
