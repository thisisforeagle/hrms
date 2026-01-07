# HRMS Feature Configuration Guide

## Overview

This HRMS system does **NOT have traditional feature toggles**, but you can disable/configure features through:

1. **Settings Configuration** (HR Settings & Payroll Settings)
2. **Role-Based Permissions** (restrict access by user role)
3. **Module Visibility** (hide workspace sidebars)
4. **Scheduled Jobs** (disable background tasks)

---

## 1. HR Settings Configuration

**Location**: `HR Settings` DocType (accessible via UI)

### Available Toggles:

#### Employee Settings
- `retirement_age` - Set retirement age
- `emp_created_by` - Employee naming method (Naming Series/Employee Number/Full Name)
- `standard_working_hours` - Default working hours

#### Reminders (Can be disabled individually)
- ✅ `send_birthday_reminders` - Birthday reminders (default: enabled)
- ✅ `send_work_anniversary_reminders` - Work anniversary reminders (default: enabled)
- ✅ `send_holiday_reminders` - Holiday reminders (default: enabled)
- `frequency` - Reminder frequency (Weekly/Monthly)

#### Leave Management
- ✅ `auto_leave_encashment` - Auto leave encashment (default: disabled)
- ✅ `leave_approver_mandatory_in_leave_application` - Require approver (default: enabled)
- ✅ `prevent_self_leave_approval` - Prevent self-approval (default: disabled)
- ✅ `show_leaves_of_all_department_members_in_calendar` - Show all leaves in calendar (default: disabled)
- ✅ `send_leave_notification` - Email notifications for leaves (default: enabled)
- ✅ `restrict_backdated_leave_application` - Block backdated leaves (default: disabled)

#### Expense Management
- ✅ `expense_approver_mandatory_in_expense_claim` - Require approver (default: enabled)
- ✅ `prevent_self_expense_approval` - Prevent self-approval (default: disabled)
- ✅ `unlink_payment_on_cancellation_of_employee_advance` - Unlink payments (default: disabled)

#### Shift & Attendance
- ✅ `allow_multiple_shift_assignments` - Multiple shifts same day (default: disabled)
- ✅ `allow_employee_checkin_from_mobile_app` - Mobile check-in (default: enabled)
- ✅ `allow_geolocation_tracking` - GPS tracking (default: disabled)

#### Recruitment
- ✅ `check_vacancies` - Check vacancies on job offer (default: disabled)
- ✅ `send_interview_reminder` - Interview reminders (default: disabled)
- ✅ `send_interview_feedback_reminder` - Feedback reminders (default: disabled)

#### Employee Exit
- `exit_questionnaire_web_form` - Exit interview form
- `exit_questionnaire_notification_template` - Exit notification template

---

## 2. Payroll Settings Configuration

**Location**: `Payroll Settings` DocType

### Available Toggles:

#### Working Days & Hours
- `payroll_based_on` - Calculate payroll based on (Leave/Attendance)
- `consider_unmarked_attendance_as` - Unmarked attendance = (Present/Absent)
- ✅ `include_holidays_in_total_working_days` - Include holidays in working days (default: disabled)
- ✅ `consider_marked_attendance_on_holidays` - Deduct for holiday absence (default: disabled)
- `max_working_hours_against_timesheet` - Max timesheet hours
- `daily_wages_fraction_for_half_day` - Half-day wage fraction (default: 0.5)

#### Salary Slip
- ✅ `disable_rounded_total` - Disable rounded total (default: disabled)
- ✅ `show_leave_balances_in_salary_slip` - Show leave balances (default: disabled)

#### Email
- ✅ `email_salary_slip_to_employee` - Email salary slips (default: enabled)
- ✅ `encrypt_salary_slips_in_emails` - Password-protect PDFs (default: disabled)
- `password_policy` - Password generation policy

#### Other Settings
- ✅ `process_payroll_accounting_entry_based_on_employee` - Employee-level accounting (default: disabled)
- ✅ `mandatory_benefit_application` - Require benefit application (default: disabled)
- ✅ `create_overtime_slip` - Auto-create overtime slips (default: disabled)

---

## 3. Disable Entire Modules/Workspaces

### Available Workspaces (Modules):

Located in: `/hrms/hrms/workspace_sidebar/`

1. **hr.json** - Core HR (Employees, Organizational Chart, Setup)
2. **leaves.json** - Leave Management
3. **expenses.json** - Expense Claims & Employee Advances
4. **shift_&_attendance.json** - Shifts, Attendance, Check-ins
5. **recruitment.json** - Job Openings, Applicants, Interviews
6. **performance.json** - Appraisals, Goals, Feedback
7. **tenure.json** - Onboarding, Separation, Exit Interviews
8. **payroll.json** - Salary, Payroll Processing
9. **tax_&_benefits.json** - Tax Slabs, Benefits, Deductions

### How to Disable a Module:

**Option A: Remove from Sidebar** (UI-based)
- Go to "Workspace Sidebar" settings
- Remove unwanted workspace items
- This hides the module from the UI but doesn't disable functionality

**Option B: Role Permissions** (Recommended)
- Restrict DocType permissions via "Role Permissions Manager"
- Remove read/write access for roles you want to restrict
- Example: Disable Recruitment for all non-HR Manager roles

**Option C: Delete Workspace File** (Advanced)
```bash
# Example: Disable recruitment module
rm /hrms/hrms/workspace_sidebar/recruitment.json

# Reload after changes
bench clear-cache
```

---

## 4. Disable Scheduled Jobs

**Location**: Frappe's Scheduled Job Type

### Active Scheduled Jobs:

From `/hrms/hrms/hooks.py`:

#### Hourly Jobs:
- `send_daily_work_summary` - Daily work summary emails
- `schedule_checkins_for_active_shift` - Auto-assign shifts
- `sync_shift_roster_data` - Sync roster data
- `mark_attendance_from_checkin` - Auto-mark attendance

#### Daily Jobs:
- `send_birthday_reminders` - Birthday emails
- `send_work_anniversary_reminders` - Anniversary emails
- `process_auto_attendance_for_all_shifts` - Auto attendance processing
- `allocate_earned_leaves` - Auto leave allocation
- `expire_leaves` - Mark expired leaves

#### Weekly/Monthly:
- `send_reminders_in_advance_weekly` - Weekly holiday reminders
- `send_reminders_in_advance_monthly` - Monthly holiday reminders

### How to Disable:

**Via UI:**
1. Go to "Scheduled Job Type" list
2. Search for the job name (e.g., "send_birthday_reminders")
3. Click on it and set "Stopped" = 1 (checked)

**Via Bench CLI:**
```bash
# Disable a specific job
bench --site [site-name] set-config pause_scheduler 0

# Or disable specific job
bench console
>>> frappe.db.set_value("Scheduled Job Type", "send_birthday_reminders", "stopped", 1)
>>> frappe.db.commit()
```

---

## 5. Features You Can Safely Disable

### If You Don't Need:

#### Recruitment Module
- **Impact**: Disables job postings, applicant tracking, interviews
- **Settings**: Remove "Recruitment" workspace
- **Permissions**: Restrict "Job Opening", "Job Applicant", "Interview" doctypes

#### Performance Management
- **Impact**: Disables appraisals, goals, performance reviews
- **Settings**: Remove "Performance" workspace
- **Permissions**: Restrict "Appraisal", "Goal", "Appraisal Template" doctypes

#### Payroll (if using external payroll)
- **Impact**: Disables salary processing, tax calculations
- **Settings**: Remove "Payroll" and "Tax & Benefits" workspaces
- **Permissions**: Restrict "Salary Slip", "Payroll Entry" doctypes
- **⚠️ Warning**: Leave and Expense modules may depend on salary structures

#### Employee Exit/Tenure
- **Impact**: Disables onboarding, separation, exit interviews
- **Settings**: Remove "Tenure" workspace
- **Permissions**: Restrict "Employee Onboarding", "Employee Separation" doctypes

#### Shift Management (if not using shifts)
- **Impact**: Disables shift assignments, roster planning
- **Settings**:
  - Disable in HR Settings: `allow_multiple_shift_assignments`
  - Remove shift-related items from workspace
- **Scheduled Jobs**: Stop `schedule_checkins_for_active_shift`, `sync_shift_roster_data`

#### Geolocation Tracking
- **Impact**: Disables GPS tracking for check-ins
- **Settings**: HR Settings → `allow_geolocation_tracking` = 0

#### Email Notifications
- **Impact**: Disables all email reminders
- **Settings**:
  - HR Settings → Uncheck all reminder options
  - Payroll Settings → `email_salary_slip_to_employee` = 0
  - HR Settings → `send_leave_notification` = 0

---

## 6. Recommended Minimal Configuration

### If You Only Need: **Basic Employee Management + Leave + Attendance**

#### Disable:
1. ❌ Recruitment (Job Openings, Interviews)
2. ❌ Performance Management (Appraisals, Goals)
3. ❌ Payroll (if external)
4. ❌ Tax & Benefits
5. ❌ Employee Exit/Onboarding
6. ❌ Shift Management (if not needed)
7. ❌ Expense Claims (if not needed)
8. ❌ All email reminders

#### Keep Enabled:
1. ✅ Core HR (Employee, Department, Branch)
2. ✅ Leave Management
3. ✅ Attendance (with mobile check-in)
4. ✅ Basic HR Settings

#### Configuration Steps:
```python
# Via Frappe Console (bench console)
hr_settings = frappe.get_doc("HR Settings")

# Disable all reminders
hr_settings.send_birthday_reminders = 0
hr_settings.send_work_anniversary_reminders = 0
hr_settings.send_holiday_reminders = 0
hr_settings.send_interview_reminder = 0
hr_settings.send_interview_feedback_reminder = 0
hr_settings.send_leave_notification = 0

# Disable geolocation
hr_settings.allow_geolocation_tracking = 0

# Disable shifts
hr_settings.allow_multiple_shift_assignments = 0

hr_settings.save()
```

---

## 7. Mobile App (PWA) Feature Control

The mobile app features are controlled by:

### Backend API Control:
- APIs in `/hrms/api/__init__.py` can be restricted via role permissions
- Each API checks user permissions before returning data

### Disable Mobile App Features:
1. **Check-in**: HR Settings → `allow_employee_checkin_from_mobile_app` = 0
2. **Geolocation**: HR Settings → `allow_geolocation_tracking` = 0
3. **Push Notifications**: Remove Firebase credentials

---

## 8. How to Apply Changes

### Method 1: Via Frappe UI (Recommended for non-developers)
1. Login as Administrator or HR Manager
2. Go to "HR Settings" or "Payroll Settings"
3. Toggle checkboxes for features you want to enable/disable
4. Click "Save"

### Method 2: Via Bench Console (For developers)
```bash
# Login to site
bench --site [your-site] console

# Python commands to modify settings
hr_settings = frappe.get_doc("HR Settings")
hr_settings.send_birthday_reminders = 0
hr_settings.save()
frappe.db.commit()
```

### Method 3: Via Fixtures (For deployment)
Add to `hrms/fixtures/hr_settings.json` and run:
```bash
bench --site [site] import-doc hrms/fixtures/hr_settings.json
```

---

## 9. Features That CANNOT Be Disabled

These are core features built into the framework:

1. **Employee DocType** - Core to the entire system
2. **User-Employee Linking** - Required for authentication
3. **Department/Branch/Designation** - Core organizational structure
4. **Document Permissions System** - Built into Frappe framework
5. **Audit Trails** - Frappe's version control

---

## Summary

### Quick Wins for Reducing Complexity:

| Feature | How to Disable | Impact |
|---------|---------------|--------|
| Birthday/Anniversary Reminders | HR Settings → Uncheck reminders | High - Stops all email spam |
| Recruitment | Remove workspace + permissions | High - Simplifies UI |
| Performance Management | Remove workspace + permissions | High - Simplifies UI |
| Geolocation Tracking | HR Settings → Disable | Medium - Privacy improvement |
| Email Salary Slips | Payroll Settings → Disable | Medium - Manual distribution |
| Shift Management | Remove from workspace | Medium - Simpler attendance |
| Interview Reminders | HR Settings → Disable | Low - Less automation |

### Recommendation:
Start by **configuring HR Settings and Payroll Settings** to disable features you don't need. Then use **role permissions** to hide doctypes from users. Only as a last resort, remove workspace files.

---

**Next Steps:**
1. Review the feature list above
2. Decide which modules you need
3. Configure settings via UI
4. Test with a non-admin user role
5. Document your configuration for deployment

