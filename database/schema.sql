-- ============================================================
-- SkillConnect - PostgreSQL Database Schema
-- Up to date with the current backend models and routes.
--
-- Includes:
-- - bookings.price
-- - job_posts
-- - job_applications
-- - conversations
-- - messages
-- - expanded preferred_language support
-- ============================================================

-- ============================================================
-- ENUM TYPES
-- ============================================================

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'user_role') THEN
        CREATE TYPE user_role AS ENUM ('customer', 'worker');
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'booking_status') THEN
        CREATE TYPE booking_status AS ENUM (
            'requested',
            'accepted',
            'rejected',
            'completed',
            'cancelled'
        );
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'booking_type') THEN
        CREATE TYPE booking_type AS ENUM ('one_time', 'weekly', 'monthly');
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'job_post_status') THEN
        CREATE TYPE job_post_status AS ENUM ('open', 'closed');
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'application_status') THEN
        CREATE TYPE application_status AS ENUM ('pending', 'accepted', 'rejected');
    END IF;
END $$;

-- ============================================================
-- 1. USERS
-- ============================================================

CREATE TABLE IF NOT EXISTS users (
    id                 SERIAL PRIMARY KEY,
    full_name          VARCHAR(100) NOT NULL,
    email              VARCHAR(255) NOT NULL UNIQUE,
    phone              VARCHAR(15) NOT NULL UNIQUE,
    password_hash      VARCHAR(255) NOT NULL,
    role               user_role NOT NULL DEFAULT 'customer',
    address            TEXT,
    preferred_language VARCHAR(10) NOT NULL DEFAULT 'en',
    profile_image_url  VARCHAR(500),
    created_at         TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at         TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 2. SERVICES
-- ============================================================

CREATE TABLE IF NOT EXISTS services (
    id          SERIAL PRIMARY KEY,
    name        VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    icon_url    VARCHAR(500),
    created_at  TIMESTAMP NOT NULL DEFAULT NOW()
);

-- ============================================================
-- 3. WORKERS
-- ============================================================

CREATE TABLE IF NOT EXISTS workers (
    id               SERIAL PRIMARY KEY,
    user_id          INTEGER NOT NULL UNIQUE,
    bio              TEXT,
    experience_years SMALLINT DEFAULT 0,
    rating_avg       NUMERIC(2, 1) DEFAULT 0.0,
    total_reviews    INTEGER DEFAULT 0,
    service_area     VARCHAR(200),
    is_available     BOOLEAN NOT NULL DEFAULT TRUE,
    created_at       TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at       TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_workers_user
        FOREIGN KEY (user_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_experience_years
        CHECK (experience_years >= 0),

    CONSTRAINT chk_rating_range
        CHECK (rating_avg >= 0 AND rating_avg <= 5),

    CONSTRAINT chk_total_reviews
        CHECK (total_reviews >= 0)
);

-- ============================================================
-- 4. WORKER SERVICES
-- ============================================================

CREATE TABLE IF NOT EXISTS worker_services (
    id          SERIAL PRIMARY KEY,
    worker_id   INTEGER NOT NULL,
    service_id  INTEGER NOT NULL,
    hourly_rate NUMERIC(8, 2),

    CONSTRAINT fk_ws_worker
        FOREIGN KEY (worker_id)
        REFERENCES workers (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_ws_service
        FOREIGN KEY (service_id)
        REFERENCES services (id)
        ON DELETE CASCADE,

    CONSTRAINT uq_worker_service
        UNIQUE (worker_id, service_id),

    CONSTRAINT chk_hourly_rate
        CHECK (hourly_rate > 0)
);

-- ============================================================
-- 5. BOOKINGS
-- ============================================================

CREATE TABLE IF NOT EXISTS bookings (
    id             SERIAL PRIMARY KEY,
    customer_id    INTEGER NOT NULL,
    worker_id      INTEGER NOT NULL,
    service_id     INTEGER NOT NULL,
    status         booking_status NOT NULL DEFAULT 'requested',
    booking_type   booking_type NOT NULL DEFAULT 'one_time',
    start_date     DATE NOT NULL,
    end_date       DATE,
    scheduled_time TIME,
    address        TEXT NOT NULL,
    notes          TEXT,
    price          INTEGER,
    created_at     TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at     TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_bookings_customer
        FOREIGN KEY (customer_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_bookings_worker
        FOREIGN KEY (worker_id)
        REFERENCES workers (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_bookings_service
        FOREIGN KEY (service_id)
        REFERENCES services (id)
        ON DELETE RESTRICT,

    CONSTRAINT chk_no_self_booking
        CHECK (customer_id != worker_id),

    CONSTRAINT chk_date_range
        CHECK (end_date IS NULL OR end_date >= start_date),

    CONSTRAINT chk_price_non_negative
        CHECK (price IS NULL OR price >= 0)
);

-- ============================================================
-- 6. REVIEWS
-- ============================================================

CREATE TABLE IF NOT EXISTS reviews (
    id          SERIAL PRIMARY KEY,
    booking_id  INTEGER NOT NULL UNIQUE,
    customer_id INTEGER NOT NULL,
    worker_id   INTEGER NOT NULL,
    rating      SMALLINT NOT NULL,
    comment     TEXT,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_reviews_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_reviews_customer
        FOREIGN KEY (customer_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_reviews_worker
        FOREIGN KEY (worker_id)
        REFERENCES workers (id)
        ON DELETE CASCADE,

    CONSTRAINT chk_rating_value
        CHECK (rating >= 1 AND rating <= 5)
);

-- ============================================================
-- 7. JOB POSTS
-- ============================================================

CREATE TABLE IF NOT EXISTS job_posts (
    id          SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    service_id  INTEGER,
    title       VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    budget      INTEGER,
    location    VARCHAR(300) NOT NULL,
    status      job_post_status NOT NULL DEFAULT 'open',
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_job_posts_customer
        FOREIGN KEY (customer_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_job_posts_service
        FOREIGN KEY (service_id)
        REFERENCES services (id)
        ON DELETE SET NULL
);

-- ============================================================
-- 8. JOB APPLICATIONS
-- ============================================================

CREATE TABLE IF NOT EXISTS job_applications (
    id            SERIAL PRIMARY KEY,
    job_post_id   INTEGER NOT NULL,
    worker_id     INTEGER NOT NULL,
    cover_letter  TEXT,
    proposed_rate INTEGER,
    status        application_status NOT NULL DEFAULT 'pending',
    created_at    TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at    TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_job_applications_post
        FOREIGN KEY (job_post_id)
        REFERENCES job_posts (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_job_applications_worker
        FOREIGN KEY (worker_id)
        REFERENCES workers (id)
        ON DELETE CASCADE,

    CONSTRAINT uq_job_application
        UNIQUE (job_post_id, worker_id)
);

-- ============================================================
-- 9. CONVERSATIONS
-- ============================================================

CREATE TABLE IF NOT EXISTS conversations (
    id          SERIAL PRIMARY KEY,
    customer_id INTEGER NOT NULL,
    worker_id   INTEGER NOT NULL,
    booking_id  INTEGER,
    created_at  TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at  TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_conversations_customer
        FOREIGN KEY (customer_id)
        REFERENCES users (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_conversations_worker
        FOREIGN KEY (worker_id)
        REFERENCES workers (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_conversations_booking
        FOREIGN KEY (booking_id)
        REFERENCES bookings (id)
        ON DELETE SET NULL
);

-- ============================================================
-- 10. MESSAGES
-- ============================================================

CREATE TABLE IF NOT EXISTS messages (
    id              SERIAL PRIMARY KEY,
    conversation_id INTEGER NOT NULL,
    sender_id       INTEGER NOT NULL,
    content         TEXT NOT NULL,
    is_read         BOOLEAN NOT NULL DEFAULT FALSE,
    created_at      TIMESTAMP NOT NULL DEFAULT NOW(),

    CONSTRAINT fk_messages_conversation
        FOREIGN KEY (conversation_id)
        REFERENCES conversations (id)
        ON DELETE CASCADE,

    CONSTRAINT fk_messages_sender
        FOREIGN KEY (sender_id)
        REFERENCES users (id)
        ON DELETE CASCADE
);

-- ============================================================
-- INDEXES
-- ============================================================

CREATE INDEX IF NOT EXISTS idx_users_email ON users (email);
CREATE INDEX IF NOT EXISTS idx_users_phone ON users (phone);
CREATE INDEX IF NOT EXISTS idx_users_role ON users (role);

CREATE INDEX IF NOT EXISTS idx_workers_user_id ON workers (user_id);
CREATE INDEX IF NOT EXISTS idx_workers_is_available ON workers (is_available);
CREATE INDEX IF NOT EXISTS idx_workers_service_area ON workers (service_area);
CREATE INDEX IF NOT EXISTS idx_workers_rating_avg ON workers (rating_avg DESC);

CREATE INDEX IF NOT EXISTS idx_ws_worker_id ON worker_services (worker_id);
CREATE INDEX IF NOT EXISTS idx_ws_service_id ON worker_services (service_id);

CREATE INDEX IF NOT EXISTS idx_bookings_customer_id ON bookings (customer_id);
CREATE INDEX IF NOT EXISTS idx_bookings_worker_id ON bookings (worker_id);
CREATE INDEX IF NOT EXISTS idx_bookings_status ON bookings (status);
CREATE INDEX IF NOT EXISTS idx_bookings_start_date ON bookings (start_date);
CREATE INDEX IF NOT EXISTS idx_bookings_booking_type ON bookings (booking_type);

CREATE INDEX IF NOT EXISTS idx_reviews_worker_id ON reviews (worker_id);
CREATE INDEX IF NOT EXISTS idx_reviews_booking_id ON reviews (booking_id);

CREATE INDEX IF NOT EXISTS idx_job_posts_customer ON job_posts (customer_id);
CREATE INDEX IF NOT EXISTS idx_job_posts_service ON job_posts (service_id);
CREATE INDEX IF NOT EXISTS idx_job_posts_status ON job_posts (status);

CREATE INDEX IF NOT EXISTS idx_job_apps_post ON job_applications (job_post_id);
CREATE INDEX IF NOT EXISTS idx_job_apps_worker ON job_applications (worker_id);

CREATE INDEX IF NOT EXISTS idx_convs_customer ON conversations (customer_id);
CREATE INDEX IF NOT EXISTS idx_convs_worker ON conversations (worker_id);
CREATE INDEX IF NOT EXISTS idx_convs_booking ON conversations (booking_id);

CREATE INDEX IF NOT EXISTS idx_msgs_conv ON messages (conversation_id);
CREATE INDEX IF NOT EXISTS idx_msgs_sender ON messages (sender_id);
CREATE INDEX IF NOT EXISTS idx_msgs_unread ON messages (is_read) WHERE is_read = FALSE;

-- ============================================================
-- DEFAULT SERVICE SEED DATA
-- ============================================================

INSERT INTO services (name, description) VALUES
    ('Plumbing', 'Pipe repairs, fittings, leak fixes, and bathroom installations'),
    ('Electrical', 'Wiring, switchboard repairs, appliance installation, and safety checks'),
    ('Carpentry', 'Furniture repair, woodwork, door/window fitting, and custom builds'),
    ('Driving', 'Personal driver services for daily commute or long-distance travel'),
    ('Cleaning', 'Home deep cleaning, kitchen cleaning, and office cleaning'),
    ('Painting', 'Interior and exterior wall painting, waterproofing, and polishing'),
    ('Gardening', 'Lawn maintenance, plant care, landscaping, and tree trimming'),
    ('Appliance Repair', 'AC, refrigerator, washing machine, and microwave servicing'),
    ('Cook', 'Daily meal preparation, tiffin services, and catering for households'),
    ('Housemaid', 'Daily housekeeping, laundry, utensil cleaning, and household chores')
ON CONFLICT (name) DO NOTHING;
