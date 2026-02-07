# FinanceDashboard-Swift

This is a comprehensive financial dashboard application developed in Swift for Apple platforms. The project is structured as a multi-project Xcode workspace, separating concerns into a main application, an API handling module, and a home screen widget.

## ✨ Features

* **Main Dashboard**: A core application to visualize financial data and market trends.
* **Crypto Integration**: Real-time cryptocurrency data tracking powered by the **CoinGecko API**.
* **API Module**: A dedicated module (`FinanceDashboardAPI`) to handle fetching and managing data from external financial and crypto APIs.
* **Home Screen Widget**: A `FinanceWidget` to provide quick-glance information directly on the user's home screen.
* **Modular Architecture**: The use of an `.xcworkspace` with multiple `.xcodeproj` files promotes a clean and scalable codebase.
* **Testing**: Includes dedicated targets for Unit Tests (`FinanceDashboardTests`) and UI Tests (`FinanceDashboardUITests`) to ensure application stability.

## 🛠️ Technologies & Architecture

* **Language**: Swift
* **Platform**: iOS / macOS
* **Data Provider**: [CoinGecko API](https://www.coingecko.com/en/api) for market-leading crypto data.
* **Architecture**: Multi-project Workspace
* **Core Components**:
    * `FinanceApp.xcworkspace`: The main workspace to be opened in Xcode.
    * `FinanceDashboard`: The main application project.
    * `FinanceDashboardAPI`: A project for the API networking layer and CoinGecko integration.
    * `FinanceDashboardApp`: A project that integrates the main app and the widget.
    * `FinanceWidget`: The widget extension.

## 🚀 Getting Started

### Prerequisites

* macOS with Xcode installed.
* Swift environment configured in Xcode.

### Installation & Build

1.  **Clone the repository:**
    ```bash
    git clone <your-repository-url>
    cd FinanceDashboard-Swift
    ```

2.  **Open the workspace in Xcode:**
    > [!IMPORTANT]
    > It is crucial to open the `.xcworkspace` file, not the `.xcodeproj` file, so that all projects and dependencies are loaded correctly.

    ```bash
    open FinanceDashboard/FinanceApp.xcworkspace
    ```

3.  **Select a Simulator or Device:**
    Choose the target device (e.g., "iPhone 15 Pro") from the scheme menu at the top of the Xcode window.

4.  **Run the application:**
    Press the "Run" button (▶) or use the shortcut `Cmd + R` to build and run the application.

## 🧪 Running Tests

The project is set up with both unit and UI tests.

* To run the tests, open the Test Navigator in Xcode (`Cmd + 6`).
* Click the "play" button next to the `FinanceDashboardTests` or `FinanceDashboardUITests` test suites to run them.
