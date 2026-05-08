# Approach, Design Choices, and Assumptions

## Summary of Approach
The core objective was to build a robust, scalable Rails application that integrates external data and provides a high-fidelity user interaction system (voting). I chose a **Domain-Driven Design (DDD)** approach combined with **Event Sourcing** for the voting system, while maintaining a clean, service-oriented architecture for external integrations.

## Key Design Choices

### 1. Event Sourcing for Voting
Instead of simple counter caches, I implemented **Rails Event Store (RES)**.
- **Why?**: This provides a full audit trail of every vote, allowing us to track *when* and *by whom* votes were cast. It also makes the system more resilient; if we need to change how we calculate scores (e.g., weighting certain users differently), we can simply replay the events into a new read model.
- **Implementation**: Used a Command Bus to separate user intent from domain logic, ensuring the controllers remain thin and focused on HTTP concerns.

### 2. Service-Oriented Data Ingestion
External API interaction is encapsulated in a tiered service structure.
- **`ExternalApiService`**: Handles the technical details of HTTP requests, retries, and error logging.
- **`EventService`**: Focuses on domain-specific logic—mapping external JSON to our internal schema and ensuring idempotent ingestion.
- **Background Processing**: Used **Sidekiq** for data ingestion to ensure a responsive UI, even when syncing thousands of events.

### 3. Modern Authentication with Clerk.com
Leveraged **Clerk.com** for identity management.
- **Why?**: Clerk provides a superior user experience (social logins, magic links) out of the box and reduces the security surface area of the Rails application.
- **Integration**: Used the middleware approach for seamless authentication checks without bloating the `User` model.

### 4. Read Model Projections
To ensure the event-sourced voting system didn't sacrifice performance, I implemented **asynchronous projections**.
- The UI reads from a flattened `event_vote_counts` table.
- This table is updated in the background whenever a vote event is published, ensuring $O(1)$ read performance for the event listing.

## Key Assumptions

1.  **Stateless User References**: I assumed that for the scope of this project, we do not need a local `users` table. Instead, we treat the Clerk `user_id` (a string) as the primary identifier across our domain events and read models.
2.  **Eventual Consistency**: I assumed that a slight delay (milliseconds) between casting a vote and seeing the updated count is acceptable, which allowed for an asynchronous projection architecture.
3.  **Idempotency of Ingestion**: I assumed the Billetto API provides unique IDs for events, which I used to prevent duplicate records during repeated sync jobs.
4.  **Public API Access**: I assumed the provided Billetto API endpoints are the primary source of truth and structured the `EventService` to handle their specific response formats.

## Testing Strategy
- **Integration Tests**: Focused on the "Happy Path" of the event-sourcing flow: Command -> Event Store -> Projection -> Read Model.
- **Service Tests**: Verified the robustness of the API ingestion and mapping logic.
- **System Tests**: Used to ensure the UI correctly reflects the state of the voting read models.
