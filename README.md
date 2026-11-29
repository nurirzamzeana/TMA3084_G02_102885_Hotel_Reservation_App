# Hotel Reservation App

[![CI](https://github.com/nurirzamzeana/TMA3084_G02_102885_Hotel_Reservation_App/actions/workflows/ci.yml/badge.svg)](https://github.com/nurirzamzeana/TMA3084_G02_102885_Hotel_Reservation_App/actions/workflows/ci.yml)

A two-screen Flutter prototype for booking a hotel room. It is a lab prototype: bookings are **not saved**.

## Student details

- Name: Nurirzam Zeana Binti Muhammad Zamri
- Matrix Number: 102885
- Group: G02
- Course: TMA3084 Software Engineering Laboratory
- Lab 06 Lesson 08, Project: Hotel Reservation App

## Screens

1. **Book a Room**: guest name, phone number, check-in date, guest slider (1 to 6), room type (Single, Double, Family), breakfast switch, hotel policy checkbox, Reserve button.
2. **Choose Your Room**: check-in date, number of guests, and one expansion panel for each room type.

## Validation

- Name: required, at least 3 characters
- Phone: required, 10 or 11 digits, numbers only
- Check-in date: required, from today to one year ahead
- Hotel policy: must be accepted

## Run and test

    flutter pub get
    flutter run
    flutter analyze
    flutter test --coverage

## Requirement and AI log

See `requirement.md` (REQ-12, AC1 to AC5) and `ai_prompt.txt`. The original AI draft of the tests is kept in `docs/ai_draft_booking_form_test.txt`.