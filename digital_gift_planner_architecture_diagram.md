@startuml
skinparam packageStyle rectangle
skinparam nodeBackgroundColor #F8F8F8
skinparam databaseBackgroundColor #F8F8F8
skinparam cloudBackgroundColor #F8F8F8
package "Digital Gift Planner Ecosystem" {

node "Frontend Client\n(Flutter, Dart, Provider)" as Frontend

node "Backend Services\n(Firebase Auth, Corporate Service)" as Backend

database "Cloud Database\n(Firestore & Local SQLite Fallback)" as DB

cloud "Google Gemini API\n(Generative AI)" as Gemini

cloud "E-commerce API\n(Product Fulfillment)" as Ecom

' Internal Application Flow
Frontend --> Backend : Authenticate user & process CSV uploads
Backend --> Frontend : Return auth state & calculated budget limits

Backend --> DB : Read/Write users, wishlists, and corporate rosters
DB --> Backend : Return synced financial data

' External API Flow
Frontend --> Gemini : Send parameters (Age, Budget, Interests)
Gemini --> Frontend : Return JSON gift recommendations

Frontend --> Ecom : Query real-world product links
Ecom --> Frontend : Return exact pricing and images

' Self loop for internal logic
Frontend -> Frontend : Execute heuristic auto-assign algorithm
}
@enduml
