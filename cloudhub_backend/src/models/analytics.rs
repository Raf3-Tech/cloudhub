use serde::{Deserialize, Serialize};

#[derive(Debug, Serialize, Deserialize)]
pub struct AnalyticsData {
    pub website_id: String,
    pub traffic: TrafficStats,
    pub visitors: VisitorStats,
    pub uptime: UptimeStats,
    pub device_types: DeviceStats,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct TrafficStats {
    pub total_requests: u64,
    pub requests_today: u64,
    pub requests_this_week: u64,
    pub bandwidth_gb: f64,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct VisitorStats {
    pub unique_visitors: u64,
    pub returning_visitors: u64,
    pub new_visitors: u64,
    pub avg_session_duration_secs: u64,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct UptimeStats {
    pub percentage: f64,
    pub downtime_minutes_this_month: u64,
    pub last_incident: Option<String>,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct DeviceStats {
    pub desktop_percent: f64,
    pub mobile_percent: f64,
    pub tablet_percent: f64,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct AdminDashboard {
    pub total_users: i64,
    pub total_websites: i64,
    pub total_domains: i64,
    pub open_tickets: i64,
    pub active_websites: i64,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct SecurityReport {
    pub website_id: String,
    pub ssl_status: SslStatus,
    pub header_analysis: HeaderAnalysis,
    pub vulnerability_score: VulnerabilityScore,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct SslStatus {
    pub enabled: bool,
    pub grade: String,
    pub expiry_days: Option<i64>,
    pub protocol: String,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct HeaderAnalysis {
    pub content_security_policy: bool,
    pub x_frame_options: bool,
    pub x_content_type_options: bool,
    pub strict_transport_security: bool,
    pub score: u8,
}

#[derive(Debug, Serialize, Deserialize)]
pub struct VulnerabilityScore {
    pub score: u8,
    pub grade: String,
    pub issues_found: u32,
    pub critical: u32,
    pub warnings: u32,
}
