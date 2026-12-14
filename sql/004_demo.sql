-- DERYCODE RA-PURE · DEMO DATA (Stage 1)
-- Every row is prefixed DEMO and flagged is_demo where the column exists.
-- Nothing here represents a real organisation, grant or beneficiary.
begin;
insert into rapure.organisations (name, reg_date, district, subcounty, mission, vision, email, phone, is_demo)
select 'DEMO · RA-PURE Community Based Organisation', date '2018-05-14', 'Kyenjojo', 'Kyenjojo Town Council',
       'DEMO mission: to improve household livelihoods through regenerative agriculture and renewable energy.',
       'DEMO vision: resilient households with clean energy and productive, healthy land.',
       'demo@rapure.example', '0700000000', true
where not exists (select 1 from rapure.organisations where is_demo);

insert into rapure.organisation_settings (org_id) select id from rapure.organisations where is_demo;

insert into rapure.households (org_id, head_name, village, subcounty, district, household_size)
select o.id, 'DEMO Household ' || g, 'Village ' || (1 + g % 12), 'Kyenjojo', 'Kyenjojo', 3 + (g % 6)
from rapure.organisations o, generate_series(1,40) g where o.is_demo;

insert into rapure.members (org_id, member_no, full_name, sex, phone, category, joined_on, status, household_id)
select o.id, 'DEMO-M-' || lpad(g::text,3,'0'), 'DEMO Member ' || g,
       case when g % 2 = 0 then 'Female' else 'Male' end, '07' || lpad((1000000+g)::text,8,'0'),
       case when g % 5 = 0 then 'Life' else 'Ordinary' end, current_date - (g * 9), 'Active',
       (select id from rapure.households h where h.org_id = o.id order by h.created_at limit 1 offset (g % 40))
from rapure.organisations o, generate_series(1,50) g where o.is_demo;

insert into rapure.farmers (org_id, farmer_no, full_name, phone, sex, village, district, farm_size_acres, joined_on, status)
select o.id, 'DEMO-F-' || lpad(g::text,3,'0'), 'DEMO Farmer ' || g, '07' || lpad((2000000+g)::text,8,'0'),
       case when g % 2 = 0 then 'Female' else 'Male' end, 'Village ' || (1 + g % 12), 'Kyenjojo',
       1 + (g % 7), current_date - (g * 12), 'Active'
from rapure.organisations o, generate_series(1,30) g where o.is_demo;

insert into rapure.beneficiaries (org_id, beneficiary_no, full_name, sex, programme, vulnerability, enrolled_on, status)
select o.id, 'DEMO-B-' || lpad(g::text,3,'0'), 'DEMO Beneficiary ' || g,
       case when g % 2 = 0 then 'Female' else 'Male' end, 'Regenerative agriculture',
       case when g % 4 = 0 then 'Female headed household' else 'Low income household' end,
       current_date - (g * 4), 'Active'
from rapure.organisations o, generate_series(1,100) g where o.is_demo;

insert into rapure.projects (org_id, code, name, category, objective, budget, location, start_date, end_date, status, progress_pct, is_demo)
select o.id, 'DEMO-P-' || g, 'DEMO Agricultural Project ' || g, 'Agriculture',
       'DEMO objective: raise yields on smallholder plots.', 40000000 + g * 5000000, 'Kyenjojo',
       current_date - 200, current_date + 160, case when g < 3 then 'Active' else 'Planned' end, 20 + g * 10, true
from rapure.organisations o, generate_series(1,5) g where o.is_demo;

insert into rapure.projects (org_id, code, name, category, objective, budget, location, start_date, end_date, status, progress_pct, is_demo)
select o.id, 'DEMO-E-' || g, 'DEMO Renewable Energy Project ' || g, 'Energy',
       'DEMO objective: solar powered irrigation and drying.', 30000000 + g * 4000000, 'Kyenjojo',
       current_date - 150, current_date + 210, 'Active', 35 + g * 15, true
from rapure.organisations o, generate_series(1,3) g where o.is_demo;

insert into rapure.donors (org_id, name, kind, country, email)
select o.id, 'DEMO Donor ' || g, 'Donor', 'Uganda', 'demo.donor' || g || '@example.org'
from rapure.organisations o, generate_series(1,3) g where o.is_demo;

insert into rapure.grants (org_id, donor_id, title, amount, status, applied_on, approved_on)
select o.id, d.id, 'DEMO Grant ' || row_number() over (), 25000000, 'Approved', current_date - 300, current_date - 250
from rapure.organisations o join rapure.donors d on d.org_id = o.id where o.is_demo;

insert into rapure.accounts (org_id, name, kind, number, opening_balance)
select o.id, 'DEMO Main Account', 'Bank', '0000000000', 12000000 from rapure.organisations o where o.is_demo;

insert into rapure.financial_transactions (org_id, txn_no, account_id, kind, amount, method, category, description, txn_date, status)
select o.id, 'DEMO-TXN-' || lpad(g::text,3,'0'), a.id, case when g % 3 = 0 then 'Income' else 'Expenditure' end,
       500000 + g * 25000, 'Bank', 'DEMO category', 'DEMO transaction ' || g, current_date - g, 'Posted'
from rapure.organisations o join rapure.accounts a on a.org_id = o.id, generate_series(1,40) g where o.is_demo;

insert into rapure.budgets (org_id, project_id, line_item, planned, actual, period)
select p.org_id, p.id, 'DEMO budget line', p.budget * 0.4, p.budget * 0.25, 'FY2026'
from rapure.projects p where p.is_demo;

insert into rapure.renewable_energy_assets (org_id, asset_no, kind, location, capacity_kw, cost, installed_on, status)
select o.id, 'DEMO-R-' || g, case when g % 2 = 0 then 'Solar irrigation' else 'Solar drying' end,
       'Kyenjojo', 2 + g, 4500000, current_date - 120, 'Working'
from rapure.organisations o, generate_series(1,6) g where o.is_demo;

insert into rapure.training_programmes (org_id, title, trainer, venue, starts_on, ends_on, participants_target, status)
select o.id, 'DEMO Training ' || g, 'DEMO Trainer', 'Kyenjojo hall', current_date - g * 20, current_date - g * 20 + 2, 25, 'Completed'
from rapure.organisations o, generate_series(1,5) g where o.is_demo;

insert into rapure.indicators (org_id, name, module, baseline, target, actual, unit, period)
select o.id, 'DEMO households adopting compost', 'agriculture', 10, 200, 84, 'households', 'FY2026' from rapure.organisations o where o.is_demo;

insert into rapure.meetings (org_id, title, kind, scheduled_for, venue, agenda, status)
select o.id, 'DEMO Board Meeting ' || g, 'Board', now() + (g * interval '14 days'), 'Kyenjojo office', 'DEMO agenda', 'Scheduled'
from rapure.organisations o, generate_series(1,3) g where o.is_demo;
commit;
