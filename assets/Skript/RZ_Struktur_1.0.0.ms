@startuml
title ITSM-Tool – RZ-Struktur (Deployment, lesbar)

left to right direction
skinparam defaultTextAlignment left
skinparam shadowing false
skinparam linetype ortho
skinparam packageStyle rectangle
skinparam componentStyle rectangle

actor "User:\nSelfservice-Portal" as USER

' ZONEN
rectangle "DMZ" as DMZ #EEE {
  node "Load Balancer\n(HA/Active-Passive)" as LB
  node "Web-Gateway\n/ Reverse Proxy" as PROXY {
    artifact "Portal-Frontend\n(HTML/JS/CSS)" as ART_PORTAL
  }
}

rectangle "INTERNES RZ-Netz" as CORE #EEF {
  node "ITSM-App-Cluster\n(2+ Nodes, N+1)" as APPCL {
    node "ITSM-App-Server A" as APP_A
    node "ITSM-App-Server B" as APP_B
  }

  database "DB-Cluster\n(Primary/Replica)" as DBC {
    artifact "ITSM-DB-Schema\n(tickets, users, kb,...)" as DB_SCHEMA
  }

  package "Integrationen" as INTEG #F7F7F7 {
    node "Mail-Gateway" as MAIL
    node "Directory Services\n(AD/LDAP/SSO/MFA)" as IDP
    node "Monitoring & Logging" as MON
  }

  package "Storage & Backup" as STOR #F7F7F7 {
    folder "File/Blob-Storage\n(Anhänge/Exports)" as STORAGE
    node "Backup-Server\n(Snapshots/Recovery)" as BKP
  }
}

rectangle "DR-Standort (optional)" as DR #FFF8E6 {
  database "DB-Replica\n(Async / Geo)" as DRDB
  folder "Backup/Archive" as DRSTORE
}

' ---------- Hauptpfad (durchgezogen) ----------
USER -[#DarkBlue]-> LB : HTTPS (Portal)
LB   -[#DarkBlue]-> PROXY : HTTPS (TLS)
PROXY -[#DarkBlue]-> APPCL : HTTPS
APPCL -[#DarkGreen,thickness=2]-> DBC
note on link #white
  JDBC/SSL (verschlüsselt)
end note

' ---------- Integrationen (gestrichelt, kurze Labels) ----------
APPCL ..[#Gray]-> MAIL    : SMTP/\nTLS
APPCL ..[#Gray]-> IDP     : SSO/\nLDAP(S)
APPCL ..[#Gray]-> STORAGE : NFS/\nObject

' ---------- Observability ----------
APPCL ..[#FireBrick]-> MON : Metriken/\nLogs
DBC   ..[#FireBrick]-> MON : DB-Health

' ---------- Backup & DR ----------
DBC ..[#Brown,dashed]-> BKP     : Snapshots/\nBackups
BKP ..[#Brown,dashed]-> DRSTORE : Replikation
DBC ..[#Brown,dashed]-> DRDB    : Async\nReplication

' ---------- Hidden edges (nur Layout) ----------
APP_A -[hidden]-> APP_B
INTEG -[hidden]-> STOR
DBC   -[hidden]-> MON

' ---------- Notizen ----------
note right of APPCL
 ITSM-Module (logisch):
  • Incident / Problem / Change
  • Service-Portal / Katalog
  • CMDB / Knowledge Base
  • Reporting / APIs
end note

note bottom of DBC
 HA/Verfügbarkeit:
  • Primary/Replica (Failover)
  • PITR / Backups
  • Verschlüsselung (TDE)
end note

legend left
<b>Linienstile</b>
—  durchgezogen: kritischer Pfad (User → App → DB)
.. gestrichelt: Integrationen / Monitoring / DR
<b>Formen</b>
node = Host/Service   database = DB-Cluster
folder = Storage      rectangle = Zone/Gruppe
endlegend
@enduml
