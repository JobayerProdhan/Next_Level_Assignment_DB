# EventHive Event & Ticket Booking Database

> **Database assignment submission.** EventHive is a PostgreSQL database project for an event and ticket-booking platform. It stores users, events and bookings, and answers practical questions about booking information, events without bookings, upcoming available events, and ticket sales revenue.

## Project Overview

EventHive is a PostgreSQL database project designed for a simple event and ticket-booking platform.

It stores information about registered users (attendees and organizers), events created by organizers, and bookings made by attendees.

The database supports practical operations such as retrieving booking details, identifying events that have never received a booking, finding available technology events, and calculating ticket sales and revenue.

The project demonstrates relational database design, including primary keys, foreign keys, constraints and relationships, together with four core SQL query concepts: INNER JOIN, NOT EXISTS, WHERE, and GROUP BY with HAVING.

---

## Design Considerations

- The database contains three tables: `users`, `events` and `bookings`.
- One user can organize multiple events.
- One user can make multiple bookings.
- One event can have multiple bookings.
- User roles use an ENUM type with two permitted values: `attendee` and `organizer`.
- Booking statuses use an ENUM type with two permitted values: `confirmed` and `cancelled`.
- User email addresses must be unique.
- Passwords are stored as hashes, never as plain text.
- Every event must have at least one total seat.
- Available seats must remain between zero and the total number of seats.
- Event prices and booking prices cannot be negative.
- A booking must contain at least one ticket.
- The booking table stores `unit_price_at_booking` to preserve historical ticket prices.
- `total_price` is generated automatically from the number of tickets and the booking-time unit price.
- Cancelled bookings are retained for historical records but excluded from confirmed ticket sales and revenue calculations.
- All three tables contain `created_at` and `updated_at` timestamps.
- Foreign keys maintain referential integrity between the tables.
- SQL keywords are written in UPPERCASE, and table aliases are used to improve query readability.

---

## Database Tables

### Users Table

Stores information about people registered on the EventHive platform. Users can participate as attendees or organizers.

**Attributes:**

- id (Primary Key, UUID, auto-generated)
- name (required)
- email (Unique, required)
- password (required, hashed)
- role (attendee or organizer, default attendee)
- created_at (automatically populated)
- updated_at (automatically populated and refreshed on update)

---

### Events Table

Stores information about events created by organizers.

**Attributes:**

- id (Primary Key, auto-incremented)
- title (required)
- description (event description)
- category (required)
- date (required)
- location (required)
- total_seats (greater than 0)
- available_seats (between 0 and total_seats)
- price (0 or more, two decimal places)
- organizer_id (Foreign Key referencing Users)
- created_at (automatically populated)
- updated_at (automatically populated and refreshed on update)

---

### Bookings Table

Stores every ticket booking made by an attendee for an event. It connects users and events while maintaining booking-related information.

**Attributes:**

- id (Primary Key, auto-incremented)
- event_id (Foreign Key referencing Events)
- attendee_id (Foreign Key referencing Users)
- tickets_booked (at least 1)
- unit_price_at_booking (0 or more, fixed at booking time)
- total_price (generated automatically from tickets_booked × unit_price_at_booking)
- status (confirmed or cancelled, default confirmed)
- created_at (automatically populated)
- updated_at (automatically populated and refreshed on update)

---

## Table Relationships

| Relationship | Forward | Reverse | Meaning |
|---|---|---|---|
| Users → Events | 1:N | N:1 | One user can organize multiple events. Each event belongs to one organizer. |
| Users → Bookings | 1:N | N:1 | One user can make multiple bookings. Each booking belongs to one attendee. |
| Events → Bookings | 1:N | N:1 | One event can have multiple bookings. Each booking belongs to one event. |
| Users ↔ Events | M:N | M:N | Users can book multiple events, and events can be booked by multiple users. The bookings table connects them and stores additional booking information. |

---

## ERD

[EventHive Database ERD](https://dbdiagram.io/d/Next_Level_database_Assignment-6b26f187458fa74b3110b1e3)

*Replace this placeholder with your actual published DrawSQL diagram URL.*

---

## queries.sql Explanation

All four SQL queries are written in the `queries.sql` file, in order, and each query is labelled with a comment.

### Query 1: INNER JOIN

**Requirement:**

Retrieve every booking with its booking ID, attendee name, event ID, event title, number of tickets booked, total price and booking status. Display the oldest bookings first.

**Explanation:**

The `bookings` table is joined with the `users` table through `attendee_id` and with the `events` table through `event_id`.

Both relationships use INNER JOIN to retrieve the corresponding attendee and event information for each booking.

The SELECT statement retrieves the required booking details, while column aliases such as `booking_id`, `attendee_name` and `event_title` make the output easier to understand.

Finally, `ORDER BY b.id ASC` sorts the results by booking ID in ascending order.

Because the foreign keys ensure that every booking references an existing attendee and event, all valid booking records can be retrieved.

---

### Query 2: NOT EXISTS

**Requirement:**

Find all events that have never received a booking. Display their event ID, title and category in ascending order of event ID.

**Explanation:**

The outer query retrieves event information from the `events` table.

The correlated subquery checks whether a booking exists for each event by matching `b.event_id` with `e.id`.

`NOT EXISTS` returns only those events for which the subquery cannot find any matching booking.

This means an event is included only if no booking record exists for it, regardless of whether other events have confirmed or cancelled bookings.

Finally, `ORDER BY e.id ASC` sorts the results by event ID in ascending order.

---

### Query 3: WHERE

**Requirement:**

Find technology events that have at least one available seat and are scheduled on or after February 1, 2027, at 9:00 AM Bangladesh time. Display their event ID, title, available seats and price. Sort the results by event date and event ID.

**Explanation:**

The query retrieves event information from the `events` table and uses the WHERE clause to filter records based on three conditions.

- `category = 'tech'` selects only technology events.
- `available_seats > 0` ensures that the event has at least one available seat.
- `date >= '2027-02-01 09:00:00+06'` includes events scheduled at or after February 1, 2027, at 9:00 AM with a UTC+6 offset.

The `AND` operator ensures that all three conditions must be satisfied.

Finally, `ORDER BY date ASC, id ASC` sorts events chronologically. If two events have the same date and time, the event with the smaller ID appears first.

---

### Query 4: GROUP BY and HAVING

**Requirement:**

Report only events with more than two confirmed bookings. For each qualifying event, show its ID, title, number of confirmed bookings, total tickets sold and revenue from confirmed bookings.

Events with the same title must remain separate. Display the highest revenue first. If two events have the same revenue, display the smaller event ID first.

**Explanation:**

The query joins the `events` table with the `bookings` table using the event ID.

The `WHERE` clause filters out cancelled bookings by keeping only records where `status = 'confirmed'`. Therefore, only confirmed bookings contribute to the calculations.

The aggregate functions calculate:

- `COUNT(b.id)` – Counts the number of confirmed bookings for each event.
- `SUM(b.tickets_booked)` – Calculates the total number of tickets sold.
- `SUM(b.total_price)` – Calculates the total revenue generated from confirmed bookings.

`GROUP BY e.id, e.title` creates a separate group for each event. Grouping by event ID ensures that events with identical titles remain separate.

The `HAVING COUNT(b.id) > 2` condition includes only events that have more than two confirmed bookings.

Finally, `ORDER BY revenue DESC, e.id ASC` sorts events by revenue in descending order. When two events generate the same revenue, the event with the smaller ID appears first.

---

## Key Features

- Three-table relational database design with primary keys and foreign keys.
- User roles and booking statuses implemented using ENUM types.
- Unique email addresses and appropriate data validation constraints.
- Automatic timestamps and update tracking.
- Historical booking price preservation.
- Automatically generated booking total prices.
- Referential integrity through foreign key constraints.
- INNER JOIN for retrieving related booking information.
- NOT EXISTS for identifying events without bookings.
- WHERE for filtering technology events based on availability and date.
- GROUP BY and HAVING for event-wise booking and revenue analysis.
- Aggregate functions including COUNT and SUM.
- Proper sorting using ORDER BY.
- Confirmed and cancelled booking management.

---

## Viva Video

**Video submission link:**

https://drive.google.com/drive/folders/1yAS0FvPxGjGmI-PHs6g1wt4SybnFnE1_?usp=drive_link

Make sure the video is publicly accessible or available to anyone with the link.

---

## Conclusion

EventHive demonstrates how an event and ticket-booking platform can be modelled using a relational PostgreSQL database.

By using three interconnected tables, appropriate constraints, ENUM types, generated columns and SQL queries, the project maintains data consistency while supporting practical operations such as booking management, event discovery, ticket sales and revenue analysis.

The project also demonstrates the practical application of SQL concepts, including joins, existence checks, filtering, grouping and aggregate functions.