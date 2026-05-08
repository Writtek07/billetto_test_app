# Billetto Test App

A modern Ruby on Rails application demonstrating event management, external API integration, and an event-sourced voting system.

## Prerequisites

- Ruby 3.3.0+
- PostgreSQL 14+
- Redis (for Sidekiq background jobs)
- Node.js & Yarn (for Tailwind CSS)

## Setup Instructions

1.  **Clone and Install Dependencies:**
    ```bash
    git clone <repo-url>
    cd billetto-test-app
    bundle install
    yarn install
    ```

2.  **Environment Configuration:**
    Create a `.env` file in the root directory:
    ```bash
    CLERK_PUBLISHABLE_KEY=pk_test_...
    CLERK_SECRET_KEY=sk_test_...
    BILLETO_API_KEYPAIR=your_api_key_if_needed
    ```

3.  **Database Setup:**
    ```bash
    rails db:prepare
    rails db:seed
    ```

4.  **Running the App:**
    Use `bin/dev` to start Rails, Sidekiq, and Tailwind watcher:
    ```bash
    bin/dev
    ```

## Design Choices & Architecture

### 1. Domain-Driven Design (DDD) & Event Sourcing
The voting system is built using **Rails Event Store (RES)** to ensure a high-fidelity audit trail and scalability.
- **Commands (`app/domain/voting/`)**: Encapsulate user intent (e.g., `UpvoteEvent`).
- **Events (`app/domain/voting.rb`)**: Persisted facts representing state changes.
- **Read Models (`app/read_models/`)**: Asynchronous projections that maintain:
  - `event_vote_counts`: Aggregated upvotes and downvotes per event.
  - `user_votes`: Individual user votes to ensure unique voting and UI state (Toggle behavior).

### 2. External API Ingestion
Data is ingested from the Billetto API using a service-oriented approach:
- **`ExternalApiService`**: A generic wrapper for REST calls using `rest-client`.
- **`EventService`**: Handles domain-specific mapping and idempotent ingestion of Billetto events.
- **`EventJob`**: Background worker (Sidekiq) for non-blocking data synchronization.

### 3. Authentication
Integrated with **Clerk.com** for robust, modern user management. The application uses the `clerk-sdk-ruby` for middleware-level authentication and `Clerk::Authenticatable` in controllers.

### 4. Code Quality & Patterns
- **Service Objects**: Decouple business logic from models and controllers.
- **Command Bus**: Decouples the web layer from the domain logic.
- **Active Job / Sidekiq**: Ensures heavy operations (API calls, event projections) don't block the request-response cycle.

## Assumptions
- **User Identity**: Since Clerk handles users externally, we store the Clerk `user_id` (string) in our event store and read models rather than a local `User` record.
- **Idempotency**: API ingestion is idempotent based on the `external_id` of the event.
- **Event Consistency**: Read models are updated asynchronously (eventual consistency), which is acceptable for a voting system.
- **Unique Voting**: Users can only like or dislike an event once. Switching from like to dislike (or vice versa) automatically removes the previous vote and updates the counts.

## Testing
Comprehensive test suite using Minitest:
- **Integration Tests**: Verify the full flow from Command -> Event Store -> Read Model.
- **Model Tests**: Ensure data integrity and validations.
- Run tests with: `rails test`
