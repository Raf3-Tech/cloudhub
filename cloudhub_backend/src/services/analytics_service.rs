use crate::errors::AppError;
use crate::models::analytics::*;
use crate::repositories::{
    user_repo::UserRepository,
    website_repo::WebsiteRepository,
    domain_repo::DomainRepository,
    ticket_repo::TicketRepository,
};

pub struct AnalyticsService {
    user_repo: UserRepository,
    website_repo: WebsiteRepository,
    domain_repo: DomainRepository,
    ticket_repo: TicketRepository,
}

impl AnalyticsService {
    pub fn new(
        user_repo: UserRepository,
        website_repo: WebsiteRepository,
        domain_repo: DomainRepository,
        ticket_repo: TicketRepository,
    ) -> Self {
        Self { user_repo, website_repo, domain_repo, ticket_repo }
    }

    pub async fn get_analytics(&self, website_id: &str) -> Result<AnalyticsData, AppError> {
        Ok(AnalyticsData {
            website_id: website_id.to_string(),
            traffic: TrafficStats {
                total_requests: 1_284_000,
                requests_today: 4_230,
                requests_this_week: 29_100,
                bandwidth_gb: 142.7,
            },
            visitors: VisitorStats {
                unique_visitors: 8_412,
                returning_visitors: 3_120,
                new_visitors: 5_292,
                avg_session_duration_secs: 187,
            },
            uptime: UptimeStats {
                percentage: 99.97,
                downtime_minutes_this_month: 13,
                last_incident: Some("2026-05-28T03:12:00Z".to_string()),
            },
            device_types: DeviceStats {
                desktop_percent: 54.3,
                mobile_percent: 38.9,
                tablet_percent: 6.8,
            },
        })
    }

    pub async fn get_security_report(&self, website_id: &str) -> Result<SecurityReport, AppError> {
        Ok(SecurityReport {
            website_id: website_id.to_string(),
            ssl_status: SslStatus {
                enabled: true,
                grade: "A+".to_string(),
                expiry_days: Some(82),
                protocol: "TLS 1.3".to_string(),
            },
            header_analysis: HeaderAnalysis {
                content_security_policy: true,
                x_frame_options: true,
                x_content_type_options: true,
                strict_transport_security: true,
                score: 95,
            },
            vulnerability_score: VulnerabilityScore {
                score: 92,
                grade: "A".to_string(),
                issues_found: 2,
                critical: 0,
                warnings: 2,
            },
        })
    }

    pub async fn get_admin_dashboard(&self) -> Result<AdminDashboard, AppError> {
        let (total_users, total_websites, total_domains, open_tickets, active_websites) = tokio::try_join!(
            async { self.user_repo.count_all().await.map_err(AppError::InternalError) },
            async { self.website_repo.count_all().await.map_err(AppError::InternalError) },
            async { self.domain_repo.count_all().await.map_err(AppError::InternalError) },
            async { self.ticket_repo.count_open().await.map_err(AppError::InternalError) },
            async { self.website_repo.count_active().await.map_err(AppError::InternalError) },
        )?;

        Ok(AdminDashboard {
            total_users,
            total_websites,
            total_domains,
            open_tickets,
            active_websites,
        })
    }
}
