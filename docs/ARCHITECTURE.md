# Architecture

## Tenancy
One database, many organisations. Every table carries `org_id`; RLS compares it with
`rapure.current_org()`, which resolves from `rapure.profiles` for the signed-in user.

## Modules to tables
| Module | Tables |
|---|---|
| Organisation | organisations, organisation_settings, documents |
| Membership | members, households |
| Agriculture | farmers, farms, crops, livestock, agricultural_records |
| Energy | renewable_energy_assets |
| Projects | projects, project_activities |
| Donors | donors, grants, funding_transactions |
| Finance | accounts, financial_transactions, budgets, procurement |
| Training | training_programmes, training_participants |
| Beneficiaries | beneficiaries |
| Marketplace | marketplace_products, marketplace_orders |
| Governance | meetings, meeting_minutes |
| HR | staff, attendance |
| M&E | indicators, monitoring_visits, reports |
| Platform | profiles, roles, permissions, role_permissions, notifications, audit_logs |

## Stages
1. Foundation and database (done)
2. Auth, organisation profile, permissions
3. Membership, farmers, beneficiaries
4. Agriculture and energy
5. Projects, donors, grants
6. Finance
7. Training, meetings, HR
8. M&E and reports
9. Offline and sync
10. Security testing, deployment, manuals
