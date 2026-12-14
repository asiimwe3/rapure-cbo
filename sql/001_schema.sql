-- DERYCODE RA-PURE · schema (Stage 1)
-- Every tenant table carries org_id so row level security can isolate organisations.
create extension if not exists pgcrypto;
create schema if not exists rapure;
create table if not exists rapure.organisations (id uuid primary key default gen_random_uuid(), created_at timestamptz not null default now(), updated_at timestamptz not null default now());
alter table rapure.organisations add column if not exists name text;

create table if not exists rapure.organisations (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  name text not null, reg_no text, reg_date date, district text, subcounty text, mission text, vision text, objectives text, phone text, email text, logo_url text, is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.organisation_settings (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  currency text not null default 'UGX', fiscal_year_start int not null default 7, timezone text not null default 'Africa/Kampala', theme text not null default 'light', logo_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.profiles (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  id uuid primary key references auth.users(id) on delete cascade, full_name text, phone text, role_key text not null default 'staff', is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.roles (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  key text primary key, label text not null, rank int not null default 100,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.permissions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  key text primary key, label text not null, module text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.role_permissions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  role_key text not null references roles(key) on delete cascade, permission_key text not null references permissions(key) on delete cascade, primary key (role_key, permission_key),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.households (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  head_name text not null, village text, parish text, subcounty text, district text, gps_lat numeric(9,6), gps_lng numeric(9,6), household_size int default 0, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.members (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  member_no text not null, full_name text not null, sex text, dob date, phone text, nin text, category text not null default 'Ordinary', joined_on date not null default current_date, status text not null default 'Active', household_id uuid references households(id) on delete set null, photo_url text, group_name text, fees_paid numeric(14,2) not null default 0,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.farmers (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farmer_no text not null, full_name text not null, phone text, sex text, household_id uuid references households(id) on delete set null, village text, district text, farm_size_acres numeric(10,2), ownership text, method text not null default 'Regenerative', joined_on date not null default current_date, status text not null default 'Active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.farms (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farmer_id uuid not null references farmers(id) on delete cascade, name text, gps_lat numeric(9,6), gps_lng numeric(9,6), size_acres numeric(10,2), soil_ph numeric(4,2), erosion_risk text, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.crops (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farm_id uuid references farms(id) on delete cascade, name text not null, season text, area_acres numeric(10,2), expected_yield_kg numeric(12,2), actual_yield_kg numeric(12,2), planted_on date, harvested_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.livestock (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farmer_id uuid not null references farmers(id) on delete cascade, kind text not null, count int not null default 0, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.agricultural_records (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farmer_id uuid references farmers(id) on delete cascade, activity text not null, method text, compost_kg numeric(12,2), manure_kg numeric(12,2), trees_planted int, record_date date not null default current_date, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.projects (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  code text not null, name text not null, category text not null default 'Agriculture', objective text, budget numeric(16,2) not null default 0, funding_source text, location text, coordinator_id uuid references profiles(id) on delete set null, start_date date, end_date date, status text not null default 'Planned', progress_pct int not null default 0, beneficiaries_target int default 0, is_demo boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.project_activities (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  project_id uuid not null references projects(id) on delete cascade, title text not null, milestone boolean not null default false, due_date date, completed_on date, status text not null default 'Pending', notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.beneficiaries (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  beneficiary_no text not null, full_name text not null, sex text, dob date, household_id uuid references households(id) on delete set null, programme text, vulnerability text, enrolled_on date not null default current_date, status text not null default 'Active', assistance text, follow_up_on date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.donors (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  name text not null, kind text not null default 'Donor', country text, contact_name text, email text, phone text, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.grants (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  donor_id uuid references donors(id) on delete set null, title text not null, amount numeric(16,2) not null default 0, currency text not null default 'UGX', status text not null default 'Applied', applied_on date, approved_on date, conditions text, project_id uuid references projects(id) on delete set null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.funding_transactions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  grant_id uuid references grants(id) on delete cascade, amount numeric(16,2) not null, received_on date not null default current_date, reference text, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.accounts (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  name text not null, kind text not null default 'Bank', number text, opening_balance numeric(16,2) not null default 0, currency text not null default 'UGX',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.financial_transactions (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  txn_no text not null, account_id uuid references accounts(id) on delete set null, kind text not null, amount numeric(16,2) not null, method text, category text, project_id uuid references projects(id) on delete set null, party text, description text, txn_date date not null default current_date, approved_by uuid references profiles(id) on delete set null, status text not null default 'Draft', voucher_no text, receipt_no text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.budgets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  project_id uuid references projects(id) on delete cascade, line_item text not null, planned numeric(16,2) not null default 0, actual numeric(16,2) not null default 0, period text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.procurement (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  item text not null, supplier text, quantity numeric(12,2), unit_cost numeric(14,2), total numeric(16,2), requested_by uuid references profiles(id) on delete set null, status text not null default 'Requested', ordered_on date, delivered_on date, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.staff (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  staff_no text not null, full_name text not null, role_title text, department text, contract_type text, contract_start date, contract_end date, gross_salary numeric(14,2), phone text, status text not null default 'Active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.attendance (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  staff_id uuid references staff(id) on delete cascade, day date not null default current_date, status text not null default 'Present', hours numeric(5,2), notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.training_programmes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  title text not null, trainer text, venue text, starts_on date, ends_on date, participants_target int, materials text, status text not null default 'Planned',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.training_participants (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  programme_id uuid not null references training_programmes(id) on delete cascade, farmer_id uuid references farmers(id) on delete set null, member_id uuid references members(id) on delete set null, attended boolean not null default false, score numeric(5,2), certificate_no text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.renewable_energy_assets (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  asset_no text not null, kind text not null, location text, capacity_kw numeric(10,2), cost numeric(16,2), installed_on date, project_id uuid references projects(id) on delete set null, status text not null default 'Working', last_service date, next_service date, notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.marketplace_products (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  farmer_id uuid references farmers(id) on delete set null, product text not null, quantity_kg numeric(12,2), unit_price numeric(14,2), available_from date, status text not null default 'Listed',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.marketplace_orders (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  product_id uuid references marketplace_products(id) on delete set null, buyer_name text, buyer_phone text, quantity_kg numeric(12,2), total numeric(16,2), ordered_on date not null default current_date, delivery_on date, status text not null default 'Pending',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.meetings (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  title text not null, kind text not null default 'Board', scheduled_for timestamptz not null, venue text, agenda text, status text not null default 'Scheduled',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.meeting_minutes (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  meeting_id uuid not null references meetings(id) on delete cascade, minutes text, resolutions text, action_points text, recorded_by uuid references profiles(id) on delete set null, recorded_on date not null default current_date,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.monitoring_visits (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  project_id uuid references projects(id) on delete cascade, visit_date date not null default current_date, officer_id uuid references profiles(id) on delete set null, findings text, gps_lat numeric(9,6), gps_lng numeric(9,6), photos jsonb default '[]'::jsonb, follow_up text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.indicators (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  name text not null, module text not null, baseline numeric(16,2), target numeric(16,2), actual numeric(16,2), unit text, period text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.reports (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  title text not null, kind text not null, period text, generated_by uuid references profiles(id) on delete set null, generated_on timestamptz not null default now(), file_url text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.documents (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  title text not null, category text not null, file_url text, mime text, size_bytes bigint, uploaded_by uuid references profiles(id) on delete set null, visibility text not null default 'Staff',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.notifications (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  user_id uuid references profiles(id) on delete cascade, title text not null, body text, read boolean not null default false, created_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
create table if not exists rapure.audit_logs (
  id uuid primary key default gen_random_uuid(),
  org_id uuid not null references rapure.organisations(id) on delete cascade,
  actor uuid references profiles(id) on delete set null, action text not null, entity text not null, entity_id uuid, before jsonb, after jsonb, at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists organisations_org_idx on rapure.organisations(org_id);
create index if not exists organisation_settings_org_idx on rapure.organisation_settings(org_id);
create index if not exists profiles_org_idx on rapure.profiles(org_id);
create index if not exists roles_org_idx on rapure.roles(org_id);
create index if not exists permissions_org_idx on rapure.permissions(org_id);
create index if not exists role_permissions_org_idx on rapure.role_permissions(org_id);
create index if not exists households_org_idx on rapure.households(org_id);
create index if not exists members_org_idx on rapure.members(org_id);
create index if not exists farmers_org_idx on rapure.farmers(org_id);
create index if not exists farms_org_idx on rapure.farms(org_id);
create index if not exists crops_org_idx on rapure.crops(org_id);
create index if not exists livestock_org_idx on rapure.livestock(org_id);
create index if not exists agricultural_records_org_idx on rapure.agricultural_records(org_id);
create index if not exists projects_org_idx on rapure.projects(org_id);
create index if not exists project_activities_org_idx on rapure.project_activities(org_id);
create index if not exists beneficiaries_org_idx on rapure.beneficiaries(org_id);
create index if not exists donors_org_idx on rapure.donors(org_id);
create index if not exists grants_org_idx on rapure.grants(org_id);
create index if not exists funding_transactions_org_idx on rapure.funding_transactions(org_id);
create index if not exists accounts_org_idx on rapure.accounts(org_id);
create index if not exists financial_transactions_org_idx on rapure.financial_transactions(org_id);
create index if not exists budgets_org_idx on rapure.budgets(org_id);
create index if not exists procurement_org_idx on rapure.procurement(org_id);
create index if not exists staff_org_idx on rapure.staff(org_id);
create index if not exists attendance_org_idx on rapure.attendance(org_id);
create index if not exists training_programmes_org_idx on rapure.training_programmes(org_id);
create index if not exists training_participants_org_idx on rapure.training_participants(org_id);
create index if not exists renewable_energy_assets_org_idx on rapure.renewable_energy_assets(org_id);
create index if not exists marketplace_products_org_idx on rapure.marketplace_products(org_id);
create index if not exists marketplace_orders_org_idx on rapure.marketplace_orders(org_id);
create index if not exists meetings_org_idx on rapure.meetings(org_id);
create index if not exists meeting_minutes_org_idx on rapure.meeting_minutes(org_id);
create index if not exists monitoring_visits_org_idx on rapure.monitoring_visits(org_id);
create index if not exists indicators_org_idx on rapure.indicators(org_id);
create index if not exists reports_org_idx on rapure.reports(org_id);
create index if not exists documents_org_idx on rapure.documents(org_id);
create index if not exists notifications_org_idx on rapure.notifications(org_id);
create index if not exists audit_logs_org_idx on rapure.audit_logs(org_id);

-- updated_at maintenance
create or replace function rapure.touch() returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end $$;

drop trigger if exists touch_organisations on rapure.organisations;
create trigger touch_organisations before update on rapure.organisations for each row execute function rapure.touch();
drop trigger if exists touch_organisation_settings on rapure.organisation_settings;
create trigger touch_organisation_settings before update on rapure.organisation_settings for each row execute function rapure.touch();
drop trigger if exists touch_profiles on rapure.profiles;
create trigger touch_profiles before update on rapure.profiles for each row execute function rapure.touch();
drop trigger if exists touch_roles on rapure.roles;
create trigger touch_roles before update on rapure.roles for each row execute function rapure.touch();
drop trigger if exists touch_permissions on rapure.permissions;
create trigger touch_permissions before update on rapure.permissions for each row execute function rapure.touch();
drop trigger if exists touch_role_permissions on rapure.role_permissions;
create trigger touch_role_permissions before update on rapure.role_permissions for each row execute function rapure.touch();
drop trigger if exists touch_households on rapure.households;
create trigger touch_households before update on rapure.households for each row execute function rapure.touch();
drop trigger if exists touch_members on rapure.members;
create trigger touch_members before update on rapure.members for each row execute function rapure.touch();
drop trigger if exists touch_farmers on rapure.farmers;
create trigger touch_farmers before update on rapure.farmers for each row execute function rapure.touch();
drop trigger if exists touch_farms on rapure.farms;
create trigger touch_farms before update on rapure.farms for each row execute function rapure.touch();
drop trigger if exists touch_crops on rapure.crops;
create trigger touch_crops before update on rapure.crops for each row execute function rapure.touch();
drop trigger if exists touch_livestock on rapure.livestock;
create trigger touch_livestock before update on rapure.livestock for each row execute function rapure.touch();
drop trigger if exists touch_agricultural_records on rapure.agricultural_records;
create trigger touch_agricultural_records before update on rapure.agricultural_records for each row execute function rapure.touch();
drop trigger if exists touch_projects on rapure.projects;
create trigger touch_projects before update on rapure.projects for each row execute function rapure.touch();
drop trigger if exists touch_project_activities on rapure.project_activities;
create trigger touch_project_activities before update on rapure.project_activities for each row execute function rapure.touch();
drop trigger if exists touch_beneficiaries on rapure.beneficiaries;
create trigger touch_beneficiaries before update on rapure.beneficiaries for each row execute function rapure.touch();
drop trigger if exists touch_donors on rapure.donors;
create trigger touch_donors before update on rapure.donors for each row execute function rapure.touch();
drop trigger if exists touch_grants on rapure.grants;
create trigger touch_grants before update on rapure.grants for each row execute function rapure.touch();
drop trigger if exists touch_funding_transactions on rapure.funding_transactions;
create trigger touch_funding_transactions before update on rapure.funding_transactions for each row execute function rapure.touch();
drop trigger if exists touch_accounts on rapure.accounts;
create trigger touch_accounts before update on rapure.accounts for each row execute function rapure.touch();
drop trigger if exists touch_financial_transactions on rapure.financial_transactions;
create trigger touch_financial_transactions before update on rapure.financial_transactions for each row execute function rapure.touch();
drop trigger if exists touch_budgets on rapure.budgets;
create trigger touch_budgets before update on rapure.budgets for each row execute function rapure.touch();
drop trigger if exists touch_procurement on rapure.procurement;
create trigger touch_procurement before update on rapure.procurement for each row execute function rapure.touch();
drop trigger if exists touch_staff on rapure.staff;
create trigger touch_staff before update on rapure.staff for each row execute function rapure.touch();
drop trigger if exists touch_attendance on rapure.attendance;
create trigger touch_attendance before update on rapure.attendance for each row execute function rapure.touch();
drop trigger if exists touch_training_programmes on rapure.training_programmes;
create trigger touch_training_programmes before update on rapure.training_programmes for each row execute function rapure.touch();
drop trigger if exists touch_training_participants on rapure.training_participants;
create trigger touch_training_participants before update on rapure.training_participants for each row execute function rapure.touch();
drop trigger if exists touch_renewable_energy_assets on rapure.renewable_energy_assets;
create trigger touch_renewable_energy_assets before update on rapure.renewable_energy_assets for each row execute function rapure.touch();
drop trigger if exists touch_marketplace_products on rapure.marketplace_products;
create trigger touch_marketplace_products before update on rapure.marketplace_products for each row execute function rapure.touch();
drop trigger if exists touch_marketplace_orders on rapure.marketplace_orders;
create trigger touch_marketplace_orders before update on rapure.marketplace_orders for each row execute function rapure.touch();
drop trigger if exists touch_meetings on rapure.meetings;
create trigger touch_meetings before update on rapure.meetings for each row execute function rapure.touch();
drop trigger if exists touch_meeting_minutes on rapure.meeting_minutes;
create trigger touch_meeting_minutes before update on rapure.meeting_minutes for each row execute function rapure.touch();
drop trigger if exists touch_monitoring_visits on rapure.monitoring_visits;
create trigger touch_monitoring_visits before update on rapure.monitoring_visits for each row execute function rapure.touch();
drop trigger if exists touch_indicators on rapure.indicators;
create trigger touch_indicators before update on rapure.indicators for each row execute function rapure.touch();
drop trigger if exists touch_reports on rapure.reports;
create trigger touch_reports before update on rapure.reports for each row execute function rapure.touch();
drop trigger if exists touch_documents on rapure.documents;
create trigger touch_documents before update on rapure.documents for each row execute function rapure.touch();
drop trigger if exists touch_notifications on rapure.notifications;
create trigger touch_notifications before update on rapure.notifications for each row execute function rapure.touch();
drop trigger if exists touch_audit_logs on rapure.audit_logs;
create trigger touch_audit_logs before update on rapure.audit_logs for each row execute function rapure.touch();
