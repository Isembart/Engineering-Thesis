mod auth;
mod db;
mod error;
mod model;
mod model_operations;
mod routes;

use axum::http::{header, Method};
use dotenv::dotenv;
use tower_http::cors::{AllowOrigin, Any, CorsLayer};

// MIGRATION
use migration::{Migrator, MigratorTrait};

#[tokio::main]
async fn main() {
    dotenv().ok();

    if let Err(e) = auth::init() {
        eprintln!("{e} (in .env or the environment)");
        std::process::exit(1);
    }

    let database_url = std::env::var("DATABASE_URL")
        .expect("DATABASE_URL must be set in .env file or environment variable");

    let pool = db::init_pool(&database_url).await;

    match Migrator::up(pool.as_ref(), None).await {
        Ok(_) => {}
        Err(e) => {
            eprintln!("Migration failed: {}", e);
            std::process::exit(1);
        }
    }

    let cors = if let Ok(origins) = std::env::var("CORS_ORIGINS") {
        let origins: Vec<_> = origins
            .split(',')
            .filter_map(|o| o.trim().parse().ok())
            .collect();
        CorsLayer::new()
            .allow_origin(AllowOrigin::list(origins))
            .allow_methods([Method::GET, Method::POST, Method::PUT, Method::OPTIONS])
            .allow_headers([header::CONTENT_TYPE, header::AUTHORIZATION])
    } else {
        CorsLayer::new()
            .allow_origin(Any)
            .allow_methods(Any)
            .allow_headers(Any)
    };

    let app = routes::router().with_state(pool.clone()).layer(cors);

    let addr = std::env::var("SERVER_ADDRESS").unwrap_or_else(|_| "0.0.0.0:3000".into());
    let listener = match tokio::net::TcpListener::bind(&addr).await {
        Ok(l) => l,
        Err(e) => {
            eprintln!("Cannot bind SERVER_ADDRESS={addr}: {e}");
            std::process::exit(1);
        }
    };
    println!("Server running at http://{}", &addr);
    auth::print_admin_token();
    axum::serve(listener, app).await.unwrap();
}
