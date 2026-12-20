-- EventHive Event & Ticket Booking · queries.sql
-- Database: PostgreSQL
-- Tables used: users, events, bookings

-- Query 1
-- Booking history: every booking with the attendee's name and event details.
-- INNER JOIN across all three tables, booking ID in ascending order.

SELECT 
  b.id AS booking_id,
    u.name AS attendee_name,
    e.id AS event_id,
    e.title AS event_title,
    b.tickets_booked,
    b.total_price,
    b.status
FROM boookings b 
JOIN users u 
  ON b.attendee_id = u.id 
JOIN events e 
  ON b.event_id = e.id 
ORDER BY b.id ASC;

-- Query 2
-- Events that have never received a booking (no row at all in bookings).
-- NOT EXISTS keeps an event out of the result if even one booking points to it,
-- whether that booking is confirmed or cancelled.

SELECT 
  e.id AS event_id,
    e.title,
    e.category 
FROM events e 
WHERE NOT EXISTS (
  SELECT 1 
  FROM boookings b 
  WHERE b.event_id = e.id
)
ORDER BY e.id ASC ;

-- Query 3
-- Technology events scheduled on or after February 1, 2027, at 9:00 AM Bangladesh time
-- that still have at least one available seat.
-- Earliest event first; ties are broken by event ID.

SELECT 
  id AS event_id, 
  title,
  available_seats,
  price 
FROM events 
WHERE category = 'tech'
  AND available_seats > 0
  AND date >= '2027-02-01 09:00:00+06'
ORDER BY date ASC, id ASC;


-- Query 4
-- Events with more than two confirmed bookings, including total tickets sold
-- and revenue earned from confirmed bookings.
-- WHERE removes cancelled bookings BEFORE grouping,
-- HAVING then keeps only events with more than two confirmed bookings.
-- Grouping by event ID keeps events with the same title separate.

SELECT
    e.id AS event_id,
    e.title,
    COUNT(b.id) AS confirmed_bookings,
    SUM(b.tickets_booked) AS total_tickets_sold,
    SUM(b.total_price) AS revenue
FROM events e
JOIN boookings b
    ON e.id = b.event_id
WHERE b.status = 'confirmed'
GROUP BY e.id, e.title
HAVING COUNT(b.id) > 2
ORDER BY revenue DESC, e.id ASC;