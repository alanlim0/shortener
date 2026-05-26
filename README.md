# URL Shortener

A high-performance, containerized URL shortening service built with Ruby on Rails. The application manages core link relationships and structural data routing through an optimized database schema.

**Live Demo:** [https://shortener-vn96.onrender.com/](https://shortener-vn96.onrender.com/) - Docker deployment

### System Stack
* **Language:** Ruby 4.0+
* **Framework:** Rails 8.1+
* **Primary Store:** PostgreSQL

---

## Environment Configuration

In production, the application enforces strict structural initialization parameters. 

### Required Production Variable
* `APP_HOST`: **Required.** Specifying the canonical fully qualified domain name (FQDN) used to generate shortened redirection paths (e.g., `shortener-vn96.onrender.com`). *Do not append trailing slashes or protocol schemes.*
* `DATABASE_URL`: Primary PostgreSQL connection string.

---

## Local Development Setup

Follow these steps to initialize your environment natively or within an isolated container system:

```bash
bundle install
bundle exec rails db:prepare
bin/rails server
```

# Test Suite Documentation

The application utilizes the native Rails `ActiveSupport::TestCase` testing framework powered by Minitest. Tests are configured to run in parallel using isolated workers to maintain a fast, continuous integration pipeline.

### Running the Tests

Execute these commands from your application terminal:

```bash
# Run the entire test suite
bin/rails test

# Run only the Link model test
bin/rails test test/models/link_test.rb
```

## Technical Specifications

### 1. URL Format Validation Engine
The platform implements rigid structural parsing to cleanly isolate and validate host parameters. It natively handles input sanitization and gracefully surfaces syntax anomalies before attempting database persistence:

* **Protocol Enforcement:** Restricts entries strictly to valid web schemas (`http` or `https`).
* **Consecutive Dot Suppression:** Identifies and blocks subdomains containing consecutive period errors (e.g., `www..domain.com`).

### 2. Collision-Proof Code Generation
Shortcodes are generated via cryptographically secure pseudo-random sequences (`SecureRandom.alphanumeric(6)`), creating a vector spacing of $62^6$ (~56.8 billion) permutations.

To guarantee scaling resilience and eliminate Time-of-Check to Time-of-Use (**TOCTOU**) race conditions under concurrent multi-threaded production loads, collisions are mitigated using a multi-tiered approach:

1. **Application-Layer Check:** An initial fast `ActiveRecord` loop filters out standard collisions in application memory.
2. **Database-Layer Isolation:** A physical `unique_index` constraint enforces uniqueness at the hardware level.

