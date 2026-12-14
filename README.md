# DERYCODE RA-PURE · CBO Management System

Community-based organisation management for Uganda: membership, farmers, regenerative
agriculture, renewable energy, projects, donors, finance, training, governance, M&E.

**Status: Stage 1 of 10 complete.** See docs/ARCHITECTURE.md for the stage plan.

## Layout
```
sql/001_schema.sql   39 tables, foreign keys, indexes, updated_at triggers
sql/002_rls.sql      row level security: every tenant table isolated by org_id
sql/003_roles.sql    14 roles, permissions, role-permission matrix
sql/004_demo.sql     demonstration data, every row prefixed DEMO
docs/                PWA console (dashboard, modules, manifest, service worker)
```

## Run the database
1. Create a Supabase project for RA-PURE (keep it separate from the hotel project).
2. SQL editor, run in order: 001, 002, 003, 004.
3. Authentication, add your account, then insert one row into rapure.profiles
   with your auth user id, org id and role_key to bootstrap the first administrator.

## Security model
Every table carries `org_id`. Policies call `rapure.current_org()` and `rapure.has_perm()`.
Financial approvals need `finance.approve`; deletion needs `admin.delete`, which only the
super administrator and executive director hold.
