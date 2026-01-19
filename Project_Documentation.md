# PulseNow Flutter App – Project Documentation

---

## Table of Contents

1. [Introduction](#introduction)
2. [Project Structure](#project-structure)
3. [Features Overview](#features-overview)
4. [API Integration](#api-integration)
5. [Data Models](#data-models)
6. [State Management (Providers)](#state-management-providers)
7. [UI Screens](#ui-screens)
8. [Error Handling & Caching](#error-handling--caching)
9. [Best Practices & Code Quality](#best-practices--code-quality)
10. [How to Run the Project](#how-to-run-the-project)

---

## 1. Introduction

PulseNow is a Flutter application for tracking cryptocurrency market data and portfolio analytics. It integrates with a backend API to provide real-time and historical data, and offers a modern, responsive UI.

---

## 2. Project Structure

```
lib/
  models/
    market_data_model.dart
    portfolio_model.dart
    analytics_model.dart
  providers/
    market_data_provider.dart
    portfolio_provider.dart
    analytics_provider.dart
  screens/
    market_data_screen.dart
    home_screen.dart
  services/
    api_service.dart
    websocket_service.dart
  utils/
    constants.dart
main.dart
test/
  portfolio_model_test.dart
...
```

- **models/**: Data models for market data, portfolio, and analytics.
- **providers/**: State management using Provider for market data, portfolio, and analytics.
- **screens/**: UI screens for main app navigation and market data.
- **services/**: API and WebSocket integration logic.
- **utils/**: Utility constants and functions.
- **test/**: Unit tests for data models.

---

## 3. Features Overview

- View live cryptocurrency market data (symbol, price, 24h change).
- Color-coded price changes (green/red).
- Search and sort market data.
- Pull-to-refresh for latest data.
- Error handling with retry and offline cache.
- View portfolio summary and analytics.
- Responsive UI for mobile devices.

---

## 4. API Integration

- **api_service.dart**: Contains methods to fetch market and portfolio data from the backend via HTTP (GET /api/market-data, GET /api/portfolio).
- **websocket_service.dart**: Handles real-time updates of market data using WebSockets.
- API responses are parsed into model objects.
- Basic error handling using try/catch and custom exceptions.

---

## 5. Data Models

- **MarketData**: Represents a crypto asset (symbol, price, change24h, changePercent24h).
- **PortfolioData**: Represents user’s portfolio summary (totalValue, totalPnl, totalPnlPercent, totalHoldings, lastUpdated).
- All models implement `fromJson` for safe parsing and null safety.

---

## 6. State Management (Providers)

- Uses the [Provider](https://pub.dev/packages/provider) package for dependency injection and state management.
- **MarketDataProvider**: Manages list of market data, loading/error state, real-time updates, and caching.
- **PortfolioProvider**: Manages portfolio summary data, loading/error state.
- Providers notify listeners to update UI on state changes.

---

## 7. UI Screens

- **MarketDataScreen**: Main screen displaying a searchable, sortable list of crypto assets.
  - Loading, error, empty, and data states are handled with dedicated widgets.
  - Pull-to-refresh triggers data reload.
  - Tapping a list item navigates to detailed view.
- **HomeScreen**: Main navigation hub for the app.
- UI components are well-commented for maintainability.

---

## 8. Error Handling & Caching

- API errors are caught and shown in the UI with retry options.
- On network failure, cached market data is shown if available.
- WebSocket errors are handled and reported to analytics.

---

## 9. Best Practices & Code Quality

- Follows Dart/Flutter best practices for null safety, async/await, and state management.
- Code is modular, readable, and well-commented.
- Unit tests are provided for model parsing (see `test/portfolio_model_test.dart`).
- UI and providers are organized with clear section comments.

---

## 10. How to Run the Project

1. **Install Flutter SDK** (https://flutter.dev/docs/get-started/install).
2. **Clone the repository** and navigate to the project directory.
3. **Install dependencies**:
   ```
   flutter pub get
   ```
4. **Run the app**:
   ```
   flutter run
   ```
5. **Run tests**:
   ```
   flutter test
   ```
6. Ensure the backend is running (see backend directory for details).

---

## Backend

- The backend project is located at `/backend` in the root directory.
- See backend README for API and database setup.

---

## Contact

For further questions, contact the project maintainer.
