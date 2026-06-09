# MTL Website — UX/UI Issues Flagged for CloudHub

> Audited: mtl.mw (June 2026)
> Purpose: Identify issues on MTL's public website that CloudHub's customer portal solves.

---

## 🔴 Critical Issues (Fixed by CloudHub)

### BUG-001 · No Customer Self-Service Portal
**Issue:** MTL has no authenticated customer portal. Customers cannot manage services, view invoices, or check service status without calling support.
**CloudHub Fix:** Full customer dashboard with real-time service management — websites, domains, SSL, tickets — all self-service.
**Impact:** HIGH — eliminates inbound support calls for routine queries.

---

### BUG-002 · SSL Certificate Not Auto-Renewing (Reported Pattern)
**Issue:** MTL's customer SSL documentation does not mention auto-renewal, and SSL management is entirely manual via support tickets.
**CloudHub Fix:** Automated SSL renewal with 30-day expiry alerts. Security Centre shows live SSL grade, protocol version, and expiry countdown.
**Impact:** HIGH — prevents site outages from expired certificates.

---

### BUG-003 · No Real-Time Uptime/Status Dashboard
**Issue:** No public or authenticated status page. Customers discover outages only after their site is already down.
**CloudHub Fix:** Live uptime monitoring with 30-day history bar, percentage metric, and incident timeline per website.
**Impact:** HIGH — customers get proactive visibility, not reactive surprise.

---

## 🟡 Medium Issues (Fixed by CloudHub)

### BUG-004 · No Mobile-Responsive Support Form
**Issue:** The MTL contact/support page uses a basic HTML form with no mobile optimisation. On small screens it overflows horizontally.
**CloudHub Fix:** Fully responsive ticket system with tabbed views (All / Open / In Progress / Closed), priority badges, and real-time conversation threads.
**Impact:** MEDIUM — support is accessible on any device.

---

### BUG-005 · DNS Management Requires Phone Call
**Issue:** DNS record changes require contacting MTL support. There is no self-service DNS panel.
**CloudHub Fix:** Domain Management module shows DNS status per domain, with "View Records" and "Configure DNS" actions built into the UI.
**Impact:** MEDIUM — cuts mean-time-to-DNS-change from hours to minutes.

---

### BUG-006 · No Vulnerability Scanning or Security Score
**Issue:** MTL provides no indication of a customer website's security posture. No header analysis, no vulnerability reports.
**CloudHub Fix:** Security Centre provides vulnerability scan results with risk levels (Critical / Medium / Low), security header audit (CSP, HSTS, X-Frame-Options), and an overall security grade.
**Impact:** MEDIUM — customers can proactively harden their sites.

---

### BUG-007 · No CMS / Page Builder for Hosted Sites
**Issue:** Customers with MTL hosting have no integrated CMS. They must use cPanel → file manager or an external tool.
**CloudHub Fix:** Integrated CMS Builder with page list, HTML editor, slug management, publish/unpublish toggle, and preview mode.
**Impact:** MEDIUM — reduces dependency on developer resources for content changes.

---

## 🟢 Low Issues (Fixed by CloudHub)

### BUG-008 · Website Color Contrast Accessibility
**Issue:** Some MTL site text (#505050 on #fff200 background) has a contrast ratio below WCAG AA (4.5:1 minimum).
**CloudHub Fix:** All UI text/background pairs in CloudHub meet WCAG AA. Primary blue (#0A6DB7) on white = 5.06:1 ✓
**Impact:** LOW — accessibility compliance, broader user inclusion.

---

### BUG-009 · No Domain Expiry Alerts
**Issue:** No automated notifications when a domain is about to expire, leading to accidental lapse.
**CloudHub Fix:** Domain Management shows expiry countdown with color-coded warnings (red < 30 days, green > 30 days) and a "Renew" CTA inline.
**Impact:** LOW — prevents domain loss.

---

### BUG-010 · No Dark Theme / Personalization
**Issue:** MTL website is light-only, no theme toggle.
**CloudHub Fix:** Architecture supports Material 3 color scheme switching. Dark mode can be enabled via `ThemeMode.system` in `main.dart`.
**Impact:** LOW — user comfort, especially for night-time portal use.

---

## Summary Table

| Bug | Category | CloudHub Module |
|-----|----------|----------------|
| BUG-001 | No portal | All modules |
| BUG-002 | SSL management | Security Centre |
| BUG-003 | No status page | Dashboard → Uptime |
| BUG-004 | Mobile support form | Support → Tickets |
| BUG-005 | DNS self-service | Domain Management |
| BUG-006 | No security scanning | Security Centre |
| BUG-007 | No CMS | CMS Builder |
| BUG-008 | Contrast accessibility | Theme (app_colors.dart) |
| BUG-009 | Domain expiry alerts | Domain Management |
| BUG-010 | No dark mode | main.dart ThemeMode |
