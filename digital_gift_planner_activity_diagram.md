@startuml
skinparam activityShape roundBox
skinparam ActivityBackgroundColor #EAEAEA
skinparam ActivityBorderColor #A0A0A0
skinparam ActivityDiamondBackgroundColor #FFFFFF
skinparam ActivityDiamondBorderColor #00A0B0

start
:Open Digital Gift Planner;

' Optional Step mirroring the Ishihara test skip in the sample
if (Profile & Budget Setup) then (Needed)
  :Set Base Currency & Total Budget;
else (Already Set)
endif

' Decision Diamond
if (Select Workflow) then (Personal Gifting)
  :Navigate to AI Planner;
  :Input Constraints (Age, Budget, Interests);
  :Generate Recommendations via Gemini;
  :Display Gift Cards with Prices;
  
  -> [on adding item];
  :Add to Wishlist & Update Dashboard Charts;

else (Corporate Gifting)
  :Navigate to Corporate Module;
  :Upload Employee CSV File;
  :Parse CSV & Calculate Per-Employee Limits;
  :Execute Heuristic Auto-Assign Algorithm;
  :Display Allocated Gift Roster;
  
  -> [on confirmation];
  :Save to Database & Update Corporate Budget;

endif

stop
@enduml
