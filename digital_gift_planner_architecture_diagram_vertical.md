@startuml
top to bottom direction
skinparam packageStyle rectangle
skinparam nodeBackgroundColor #F8F8F8
skinparam databaseBackgroundColor #F8F8F8
skinparam cloudBackgroundColor #F8F8F8
skinparam nodesep 60
skinparam ranksep 60
package "Digital Gift Planner Ecosystem" {

cloud "Google Gemini API\n(Generative AI)" as Gemini
cloud "E-commerce API\n(Product Fulfillment)" as Ecom

node "Frontend Client\n(Flutter, Dart, Provider)" as Frontend

node "Backend Services\n(Firebase Auth, Corporate Service)" as Backend

database "Cloud Database\n(Firestore & Local SQLite)" as DB

' Keep the clouds side-by-side at the top
Gemini -[hidden]right-> Ecom

' External API Flow (Top to Middle)
Gemini <--> Frontend : Send Parameters (Age, Budget)\nReturn JSON Recommendations
Ecom <--> Frontend : Query Real-world Links\nReturn Exact Pricing & Images

' Internal Application Flow (Middle to Bottom)
Frontend <--> Backend : Authenticate User & Process CSV\nReturn Auth State & Budget Limits

' Database Flow (Bottom)
Backend <--> DB : Read/Write Users & Wishlists\nReturn Synced Financial Data

' Self loop for internal logic
Frontend -left-> Frontend : Execute Heuristic\nAuto-Assign Algorithm
}
@enduml
