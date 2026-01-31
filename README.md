# Spendee 💳

Spendee is a premium, high-performance personal finance management application built with **Flutter**. It empowers users to take full control of their financial life through seamless tracking, multi-account management, and insightful analytics, all powered by a robust **SQLite** local database.

## ✨ Key Features

### 🏦 Multi-Account Management
*   **Asset Tracking**: Add and manage multiple accounts (e.g., Bank Mandiri, Bank BRI, Cash, Digital Wallets).
*   **Customizable Profiles**: Assign unique colors and icons to each account for quick visual identification.
*   **Starting Balances**: Set initial balances to accurately reflect your current financial state.

### 💰 Transaction Tracking
*   **Income & Expenses**: Easily log daily transactions with titles, amounts, and categories.
*   **Categorization**: Organize spending with customizable categories to understand where your money goes.
*   **Date & Time Logging**: Precise transaction history for accurate reporting.

### 📊 Advanced Analytics & Balance Logic
*   **Dynamic Portfolio Balance**: Real-time calculation of your total wealth:
    `Total = Base Adjustment + Σ(Account Balances) + Σ(Income) - Σ(Expenses)`
*   **Visual Statistics**: Beautifully crafted charts showing spending patterns (Weekly/Monthly breakdown).
*   **Category Breakdown**: See percentage-wise spending across different categories.

### 🔍 User Experience & UI
*   **Premium Design**: Modern, glassmorphic UI with smooth gradients and micro-animations.
*   **Compact Lists**: Minimalist and efficient data display for quick scanning.
*   **Search & Filters**: Find transactions or accounts instantly with real-time search functionality.
*   **Secure Authentication**: Local session management for user privacy.

## 🛠 Tech Stack

*   **Framework**: [Flutter](https://flutter.dev) - For a beautiful cross-platform experience.
*   **Database**: [Drift (SQLite)](https://drift.simonbinder.eu/) - High-performance reactive local persistence.
*   **Navigation**: [GoRouter](https://pub.dev/packages/go_router) - Declarative routing and deep linking.
*   **Architecture**: Service-based architecture for clean code and scalability.

## 🚀 Getting Started

### Prerequisites
*   Flutter SDK (Latest Stable)
*   Dart SDK

### Installation
1.  **Clone the repository**:
    ```bash
    git clone https://github.com/yourusername/spendee.git
    cd spendee
    ```
2.  **Install dependencies**:
    ```bash
    flutter pub get
    ```
3.  **Generate Database Code**:
    Spendee uses Drift. Run the build runner to generate the database schema:
    ```bash
    dart run build_runner build --delete-conflicting-outputs
    ```
4.  **Run the app**:
    ```bash
    flutter run
    ```

## 🗺 Roadmap (Future Enhancements)

*   [ ] **Cloud Sync**: Optional cloud backup for multi-device synchronization.
*   [ ] **Budgeting**: Set monthly limits for specific categories.
*   [ ] **Recurring Transactions**: Auto-log monthly bills or salaries.
*   [ ] **Export Reports**: Generate PDF/CSV reports for tax or accounting purposes.
*   [ ] **Biometric Lock**: Fingerprint/FaceID protection for sensitive financial data.

## 📄 License
This project is licensed under the MIT License - see the LICENSE file for details.

---
*Developed with ❤️ by Untung Budiman*
