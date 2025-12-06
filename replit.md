# SpikeTrade Professional Indicator Platform

## Overview
SpikeTrade is a **web-based** indicator application with a REST API backend for real-time stock market analysis and signal generation. Its primary purpose is to provide comprehensive tools for technical analysis, backtesting, and indicator-based signal detection. This is a **pure indicator app** - trade execution has been removed.

**Deployment Target: Railway.app**

## User Preferences
- Software rendering mode (`-Dprism.order=sw`) for compatibility
- GTK platform for Linux display

## System Architecture
The application is built on Java 19 (GraalVM) with JavaFX 19 for the desktop UI and gRPC for backend communication, utilizing Protocol Buffers for data serialization. Gradle 8.5 manages the build process.

**UI/UX Decisions:**
- The primary interface is a "Strategies Tab" featuring a 2x2 grid layout for four preset strategies: Momentum Scalper, Mean Reversion, Penny Breakout, and Smart Money.
- Each strategy is controlled by four dial-based quality controls (Momentum Drive, Liquidity Pulse, Reversal Guard, Risk Envelope) replacing traditional configuration tabs.
- The design employs an Apple/iMac-inspired light theme (#F5F5F7 background, #FFFFFF cards, #0071E3 accent) with custom circular `DialControl` components.
- A "Global/Individual Dial Mode Toggle" allows users to control whether dial adjustments apply globally to all strategies or only to a selected strategy card.
- A "Real-Time Exhaustion Display" is integrated into the GUI's ticker table, providing color-coded status updates for manual trading decisions.

**Technical Implementations & Feature Specifications:**
- **Strategy-Centric UI:** Dials (0-100%) scale underlying parameters. 0% represents dampened settings, 50% baseline, and 100% amplified.
- **Dual Probability System for Entry:** Uses two probabilities for signal generation: a "Regular Probability" (logistic regression) and an "Adaptive Probability" that uses ATR-normalized ROC values for better performance in volatile markets. A signal passes if either probability exceeds the unified 50% threshold (`highProbThreshold`). GUI displays "Buy Probability (R/A)" showing both probabilities.
- **Dual Probability System for Exit (Exhaustion):** Mirrors the entry system for exit signals. Uses "Regular Exhaustion Probability" (raw indicator deltas) and "Adaptive Exhaustion Probability" (ATR-normalized deltas). Both use logistic regression with configurable weights. GUI displays exhaustion as "STATE (XX% / XX%)" showing both probabilities.
- **Spike Exhaustion Detection System:** Detects spike peaks using a state machine (`SpikeExhaustion.java`) and fast indicators (e.g., 5-period ROC, 7-period RSI) with the dual probability system.
- **Dial-to-Configuration Wiring:** Implements bidirectional synchronization between the Strategies tab dials and the Configuration/Advanced tab settings.
- **Backend API:** The gRPC backend on `localhost:50051` handles stock data fetching, analysis, signal generation, probability calculations, and notification delivery.
- **Key Tabs:**
    - **Strategies Tab:** The main interface with 4 preset strategy cards and dial-based controls.
    - **Ticker Analysis Tab:** Provides real-time stock analysis with technical indicators.
    - **Backtesting Tab:** Facilitates historical trade simulation and strategy testing.
    - **Configuration Tab:** Allows advanced parameter tuning.
    - **Signal Rules Tab:** For configuring custom trading signal rules.
- **Notifications:** Supports email, SMS, and popup alerts for signals.

**System Design Choices:**
- **Microservices-like architecture:** gRPC for efficient communication between the JavaFX frontend and the Java backend.
- **Configurability:** Extensive use of JSON configuration files (`indicator_calibration.json`, `spiketrade_config.json`) for trained indicator win rates and application settings.
- **Scalability:** The architecture allows for independent evolution of the frontend UI and backend services.

## External Dependencies
- **Questrade API:** For financial market data (quote service only).
- **gRPC:** For inter-service communication.
- **Protocol Buffers:** For data serialization.
- **JavaFX:** For graphical user interface development.

## Recent Changes (December 2024)

**Trade Functionality Removal (December 2024):**
- Removed SnapTrade SDK integration and brokerage connection features
- Removed OrderWindow.java (order entry UI)
- Removed CredentialDialog.java (credentials UI)
- Removed SnapTradeClient.java (brokerage connection)
- App is now a pure indicator/signal platform without trade execution
- Questrade quote service retained for price data
- All configurations, signal generation, and Discord streaming retained

## Performance Optimizations
**GUI Performance:**
- `DEBUG_LOGGING` flag controls verbose console output (set to `false` for production)
- `debugLog()` helper method for conditional logging in hot paths
- `scheduleTableRefresh()` implements 100ms throttled/batched table updates to reduce JavaFX thread overhead
- Quote stream, signal stream, and polling callbacks use controlled logging

**Network Connectivity:**
- gRPC client with keepalive settings (30s interval, 5s timeout)
- Increased message size limits (100MB max)
- Async executor for non-blocking gRPC calls
- HTTP/2 protocol support in QuestradeClient
- Connection pooling with 10 max connections per route
- Optimized socket timeouts (30s connect, 60s read)

## Web Architecture (Railway Deployment)

**Backend (SparkJava REST API):**
- `src/main/java/com/spiketrade/web/WebServer.java` - REST API endpoints
- `src/main/java/com/spiketrade/web/WebMain.java` - Web application entry point

**Frontend (Static HTML/CSS/JS):**
- `public/index.html` - Dashboard UI
- `public/styles.css` - Dark theme styling
- `public/app.js` - API client and UI logic

**REST API Endpoints:**
- `GET /api/health` - Health check
- `POST /api/connect` - Connect with Questrade token
- `GET /api/symbols` - Get active symbols
- `POST /api/symbols` - Add symbols to watch
- `DELETE /api/symbols/:symbol` - Remove symbol
- `GET /api/signals` - Get latest signals
- `GET /api/indicators/:symbol` - Get indicators
- `GET /api/config` - Get configuration
- `POST /api/config` - Update configuration
- `POST /api/trading/start` - Start signal monitoring
- `POST /api/trading/stop` - Stop signal monitoring

**Deployment Files:**
- `Dockerfile` - Multi-stage build (Gradle 8.5 + Java 19)
- `railway.json` - Railway deployment configuration

## Build & Run
- **Build:** `./gradlew build` (Java 19 with GraalVM)
- **Run Web:** `./start-web.sh` or `./gradlew runWeb` (launches web server on port 5000)
- **Run Desktop (legacy):** `./gradlew run` (launches JavaFX GUI)

## Railway Deployment
1. Push code to GitHub
2. Connect Railway to your GitHub repository
3. Railway will automatically detect the Dockerfile and deploy
4. Set environment variable `QUESTRADE_REFRESH_TOKEN` if needed
