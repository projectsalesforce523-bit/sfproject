# Airline Management System

## Overview

This is a **Salesforce-based Airline Management System** built using Lightning Web Components (LWC), Apex controllers, and custom objects. The system enables end-to-end airline operations including flight search, ticket booking, seat selection, payment processing, passenger management, loyalty program tracking, baggage management, and check-in functionality. The application is designed to be deployed to a Salesforce org using Salesforce DX (SFDX) from VS Code.

## User Preferences

Preferred communication style: Simple, everyday language.

## System Architecture

### Platform & Framework
- **Platform**: Salesforce (Salesforce DX project structure)
- **Frontend**: Lightning Web Components (LWC) for modern, reactive UI
- **Backend**: Apex controllers for business logic
- **API Version**: Salesforce API v60.0
- **Development Tool**: VS Code with Salesforce Extensions

**Rationale**: Salesforce platform provides enterprise-grade security, scalability, and built-in features like authentication, data storage, and workflow automation. LWC offers modern JavaScript framework capabilities within the Salesforce ecosystem.

### Data Model Architecture

The system uses **custom Salesforce objects** with lookup relationships to model airline operations:

1. **Flight__c** - Core flight information (flight number, route, schedule, status, capacity)
2. **Passenger__c** - Passenger profiles with loyalty status tracking
3. **Booking__c** - Links passengers to flights with booking status and seat information
4. **Seat__c** - Seat inventory with class assignment and availability tracking
5. **Baggage__c** - Baggage tracking linked to bookings and passengers
6. **Payment__c** - Payment records linked to bookings
7. **LoyaltyPoints__c** - Loyalty program points tracking per passenger

**Design Pattern**: Lookup relationships create a normalized data structure that prevents data duplication and maintains referential integrity. This allows cascading updates (e.g., flight cancellation auto-updates all related bookings).

### Business Logic Layer (Apex Controllers)

The application follows a **controller-per-domain** pattern:

- **FlightController**: Flight search, availability checks, status updates (schedule/cancel/delay)
- **BookingController**: Booking lifecycle management, overbooking logic, check-in process, cancellations
- **PassengerController**: Passenger CRUD operations, dashboard data aggregation, loyalty points calculation
- **SeatController**: Seat map generation, seat initialization, seat assignment with class-based logic
- **PaymentController**: Mock payment processing with status management (Paid/Pending/Refunded)
- **BaggageController**: Baggage status tracking and lifecycle management

**Rationale**: Separation of concerns improves maintainability and testability. Each controller handles a specific domain, making it easier to extend functionality without impacting other areas.

### Presentation Layer (Lightning Web Components)

The UI is built using **composable LWC components**:

- **flightSearch**: Search interface with origin/destination/date filters
- **seatMap**: Interactive seat grid visualization with class-based color coding
- **ticketBooking**: Multi-step booking flow orchestrator (progress indicator pattern)
- **passengerDetails**: Passenger information capture form
- **paymentPage**: Mock payment UI with multiple payment methods
- **myBookings**: Passenger booking dashboard with status filtering
- **loyaltyDashboard**: Loyalty points tracking and redemption value display

**Component Communication**: Components use custom events (`@api` properties and `dispatchEvent`) for parent-child communication, maintaining loose coupling.

### Key Business Workflows

1. **Booking Flow**: Multi-step wizard pattern (Search → Passenger Details → Seat Selection → Payment → Confirmation)
   - Progress indicator tracks user position
   - Each step validates before proceeding
   - State management handled in orchestrator component

2. **Overbooking Detection**: Server-side validation compares booking count against flight capacity
   - Auto-waitlists bookings when capacity exceeded
   - Status automatically updated based on availability

3. **Flight Cancellation Cascade**: Trigger-based updates (implied)
   - Flight status change triggers booking status updates
   - Payment refund processing initiated automatically

4. **Seat Assignment**: Class-based pricing and visual differentiation
   - Color-coded seat map (Green=Available, Red=Booked, Yellow/Blue/Purple for classes)
   - Real-time availability updates

5. **Loyalty Program**: Points calculation and redemption
   - Points earned on booking completion
   - Redemption value display ($1 per 10 points conversion)

### Security & Access Control

- **Email-based passenger lookup**: Users access their data via email authentication
- **Salesforce standard security**: Field-level security, object permissions, sharing rules (configured via Salesforce setup)
- **No custom authentication**: Relies on Salesforce platform security

**Rationale**: Leveraging Salesforce's built-in security reduces custom code vulnerabilities and provides enterprise-grade access control.

## External Dependencies

### Salesforce Platform Services
- **Salesforce DX (SFDX)**: Project structure, metadata deployment, org management
- **Salesforce Core Platform**: Data storage, authentication, workflow automation
- **Lightning Platform**: LWC runtime, Aura framework compatibility

### Third-Party Integrations (Planned/Mock)
- **Payment Gateway**: Currently mocked in PaymentController (ready for real integration)
- **Email Notifications**: Salesforce standard email alerts (flight delays, booking confirmations)
- **PDF/QR Code Generation**: Boarding pass generation (implementation pending)

### Development Tools
- **VS Code**: Primary IDE
- **Salesforce Extensions for VS Code**: SFDX integration, metadata deployment
- **Node.js**: Required for Salesforce CLI and validation scripts

### Package Dependencies
- Package name: "AirlineManagementSystem"
- Version: 1.0.0.NEXT (semantic versioning)
- Login URL: https://login.salesforce.com (production/developer org)

**Note**: The system is designed to be deployed to any Salesforce org (Developer, Sandbox, or Production) using the standard SFDX deployment workflow.