# 🏦 TD Bank Canada - Mobile Banking App

A modern, feature-rich mobile banking application built with Flutter, simulating the TD Bank Canada banking experience with beautiful UI/UX, animations, and comprehensive banking features.

![Flutter](https://img.shields.io/badge/Flutter-3.9.2-blue?logo=flutter)
![Dart](https://img.shields.io/badge/Dart-3.0+-blue?logo=dart)
![Platform](https://img.shields.io/badge/Platform-iOS%20%7C%20Android%20%7C%20Web%20%7C%20Desktop-green)

---

## 🔗 Project Links

### 📦 **GitHub Repository:**
**Link:** `https://github.com/YOUR_USERNAME/banking_app`

> Replace `YOUR_USERNAME` with your actual GitHub username after pushing the code

### 🌐 **Live Demo (GitHub Pages):**
**Link:** `https://YOUR_USERNAME.github.io/banking_app/`

> This link will work after deploying to GitHub Pages (see deployment instructions below)

---

## 📱 About This App

This is a fully functional banking application UI that replicates a modern mobile banking experience. The app features stunning animations, a clean interface with dark mode support, and comprehensive account management capabilities.

**User Profile:**
- **Name:** Ashanpreet Kaur
- **Email:** dhillonashan@gmail.com
- **Customer ID:** TD-2025-001234

---

## ✨ Key Features

### 🎨 **User Interface & Experience**
- **Animated Welcome Screen** with dynamic gradient backgrounds
- **Dark Mode / Light Mode** toggle with smooth transitions
- **Responsive Design** that works on all screen sizes
- **Beautiful Card-Based UI** with shadows and elevation
- **Smooth Animations** throughout the app (fade, slide, scale effects)
- **Custom Color Scheme** matching TD Bank Canada branding (#00A758 green)

### 🏠 **Welcome Screen Features**
- Dynamic greeting based on time of day (Good Morning/Afternoon/Evening/Night)
- Real-time date and time display
- Animated floating bubbles background
- Interactive feature cards showcasing:
  - **🔒 Bank-Grade Security Features**
    - 256-bit Encryption
    - Biometric Login (Fingerprint & Face ID)
    - Two-Factor Authentication
    - Real-time transaction alerts
    - Fraud Protection
    - PCI-DSS compliant payments
  - **⚡ Lightning Fast Features**
    - Instant money transfers
    - Quick bill payments
    - Smart intuitive interface
    - Real-time transaction updates
    - Fast card access
    - Quick spending insights
  - **🌟 24/7 Availability**
    - Live customer support
    - In-app chat support
    - Email support (2-hour response)
    - Global access
    - No downtime
    - Emergency card freezing

### 💰 **Account Management**
- **Multiple Account Types:**
  - **Chequing Account** (****1234) - $2,500.50
  - **Savings Account** (****5678) - $10,000.00
  - **Credit Card** (****9012) - -$1,250.75
- **Total Balance Display** with animated cards
- **Account Statistics** showing active accounts count
- **Beautiful Account Cards** with:
  - Color-coded account types
  - Gradient backgrounds
  - Account icons
  - Balance display
  - Quick tap-to-view access

### 📊 **Transaction History**
- **Detailed Transaction List** with:
  - Transaction description
  - Date and time stamps
  - Credit/Debit indicators
  - Color-coded amounts (green for credits, red for debits)
  - Transaction category badges
  - Animated list items with staggered entrance
- **Transaction Details Modal** showing:
  - Full transaction information
  - Transaction ID and reference number
  - Payment method
  - Transaction category
  - Transaction status (Completed)
  - Download receipt option
  - Share receipt option
  - Report issue functionality

### 🔐 **Security & Privacy**
- **Authentication Options:**
  - Biometric login (Fingerprint/Face ID)
  - Two-Factor Authentication (2FA)
  - PIN code protection
  - Change PIN functionality
- **Privacy Controls:**
  - Data encryption toggle
  - Auto-lock after inactivity
  - Login history tracking
  - Trusted devices management
- **Security Monitoring:**
  - Push notifications for alerts
  - Transaction alerts
  - Suspicious activity reporting
  - Blocked accounts management

### 👤 **Profile Management**
- **Personal Information:**
  - Full name display
  - Email address
  - Phone number: +1 (555) 123-4567
  - Address: 123 Main Street, New York, NY
  - Customer ID
- **Profile Settings:**
  - Edit profile option
  - Profile picture (avatar)

### 🏦 **Bank Information**
- **Branch Details:**
  - Bank Name: TD Bank Canada
  - Location: Toronto Downtown, ON M5H 1H1
  - Transit Number: 10402
  - Institution Number: 004
  - Account Opened: January 15, 2023
- **Banking Hours:**
  - Mon-Fri: 9:00 AM - 5:00 PM
  - Sat: 10:00 AM - 2:00 PM

### 💳 **Digital Wallet Integration**
- **Apple Wallet Support**
  - Add TD cards to Apple Wallet
  - Contactless payment setup
  - Card selection interface
- **Google Pay** (Coming Soon)
- **Samsung Pay** (Coming Soon)

### ⚙️ **Settings**
- **Appearance Settings:**
  - Dark/Light mode toggle
  - Theme persistence
- **Account Settings:**
  - Profile management
  - Security & Privacy access
- **Notifications:**
  - Push notification controls
  - Transaction alert preferences
- **Quick Actions:**
  - Logout functionality
  - App information

### 🔔 **Notifications System**
- Notification badge indicator
- Real-time alert system
- SnackBar messages for user feedback
- Success/Error toast notifications

---

## 🎯 Transaction Categories

The app automatically categorizes transactions:
- 💳 **Groceries & Food** - Grocery stores, supermarkets
- 🚗 **Transportation** - Gas, fuel, Uber rides
- 🍽️ **Dining & Restaurants** - Restaurants, cafes, coffee shops
- 💰 **Income** - Salary deposits, payroll
- 💸 **Money Transfer** - Account transfers
- ⚡ **Utilities & Bills** - Electric, water, internet bills
- 🛒 **Online Shopping** - E-commerce purchases
- 📱 **Subscriptions** - Monthly subscriptions
- 📦 **General** - Other transactions

---

## 🗂️ Sample Data

### Accounts
The app includes three pre-configured accounts with realistic balances:

| Account Type | Account Number | Balance |
|-------------|----------------|---------|
| Chequing | ****1234 | $2,500.50 |
| Savings | ****5678 | $10,000.00 |
| Credit Card | ****9012 | -$1,250.75 |

### Transactions
Over 50+ sample transactions across all accounts including:
- **Chequing Account:** Salary deposits, bill payments, grocery shopping, dining, entertainment
- **Savings Account:** Transfers, freelance income, interest payments
- **Credit Card:** Online purchases, subscriptions, shopping

---

## 🛠️ Technical Implementation

### Architecture
- **State Management:** ChangeNotifier for theme management
- **Data Layer:** JSON-based local data storage
- **Navigation:** MaterialPageRoute with custom transitions
- **Animations:** Custom animation controllers, Tween animations

### Key Components
1. **ThemeNotifier** - Manages dark/light mode state
2. **DataRepository** - Loads accounts and transactions from JSON
3. **Models:**
   - Account (type, account number, balance)
   - TransactionItem (date, description, amount)

### Screens
1. **WelcomeScreen** - Animated landing page with gradient background
2. **AccountListScreen** - Displays all accounts with total balance
3. **TransactionsScreen** - Shows transaction history for selected account
4. **ProfileScreen** - User profile information
5. **SettingsScreen** - App settings and configurations
6. **SecurityPrivacyScreen** - Security and privacy controls

### UI Features
- **Gradient Backgrounds** with animated transitions
- **Glass-morphism Effects** for buttons and cards
- **Staggered Animations** for list items
- **Bottom Sheets** for modal content
- **Custom Dialogs** for interactive elements
- **SnackBars** for user feedback

---

## 📦 Dependencies

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8  # iOS-style icons
  intl: any                 # Date/time formatting

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0     # Code quality
```

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.9.2 or higher
- Dart 3.0 or higher
- Android Studio / VS Code with Flutter extensions

### Installation

1. **Clone the repository:**
   ```bash
   git clone <repository-url>
   cd banking_app
   ```

2. **Install dependencies:**
   ```bash
   flutter pub get
   ```

3. **Run the app:**
   ```bash
   flutter run
   ```

4. **Build for specific platforms:**
   ```bash
   # Android
   flutter build apk
   
   # iOS
   flutter build ios
   
   # Web
   flutter build web
   
   # Windows
   flutter build windows
   ```

---

## 🌐 Deploy to GitHub Pages (Get Live Demo Link)

Follow these steps to deploy your app on GitHub Pages and get the live demo link:

### Step 1: Build Web Version
```bash
flutter build web --base-href "/banking_app/"
```

### Step 2: Push to GitHub
```bash
# Initialize git (if not already done)
git init

# Add all files
git add .

# Commit changes
git commit -m "Initial commit - Banking App"

# Add remote (replace YOUR_USERNAME with your GitHub username)
git remote add origin https://github.com/YOUR_USERNAME/banking_app.git

# Push to main branch
git push -u origin main
```

### Step 3: Deploy to GitHub Pages

**Option A: Using GitHub Actions (Automatic - Recommended)**

1. Create `.github/workflows/deploy.yml` file with this content:
```yaml
name: Deploy to GitHub Pages

on:
  push:
    branches: [ main ]

jobs:
  build:
    runs-on: ubuntu-latest
    
    steps:
    - uses: actions/checkout@v3
    
    - name: Setup Flutter
      uses: subosito/flutter-action@v2
      with:
        flutter-version: '3.9.2'
        channel: 'stable'
    
    - name: Install dependencies
      run: flutter pub get
    
    - name: Build web
      run: flutter build web --base-href "/banking_app/"
    
    - name: Deploy to GitHub Pages
      uses: peaceiris/actions-gh-pages@v3
      with:
        github_token: ${{ secrets.GITHUB_TOKEN }}
        publish_dir: ./build/web
```

2. Push this workflow file:
```bash
git add .github/workflows/deploy.yml
git commit -m "Add GitHub Pages deployment workflow"
git push
```

**Option B: Manual Deployment**

1. Install gh-pages package globally:
```bash
npm install -g gh-pages
```

2. Deploy build folder:
```bash
gh-pages -d build/web
```

### Step 4: Enable GitHub Pages

1. Go to your repository on GitHub: `https://github.com/YOUR_USERNAME/banking_app`
2. Click on **Settings** tab
3. Scroll down to **Pages** section (left sidebar)
4. Under **Source**, select branch: `gh-pages` and folder: `/ (root)`
5. Click **Save**
6. Wait 1-2 minutes for deployment

### Step 5: Get Your Links! 🎉

After deployment completes, you'll have these two links:

1. **GitHub Repository:** `https://github.com/YOUR_USERNAME/banking_app`
2. **Live Demo:** `https://YOUR_USERNAME.github.io/banking_app/`

Share both links with your teacher!

### Troubleshooting

**If the live link doesn't work:**
- Make sure you built with correct base-href: `--base-href "/banking_app/"`
- Check GitHub Pages is enabled in repository settings
- Wait a few minutes after deployment
- Clear browser cache and try again
- Make sure repository is **public** (not private)

---

## 📂 Project Structure

```
banking_app/
├── lib/
│   └── main.dart                 # Main application file (3000+ lines)
├── assets/
│   └── data/
│       ├── accounts.json         # Account data
│       └── transactions.json     # Transaction data
├── android/                      # Android-specific files
├── ios/                          # iOS-specific files
├── web/                          # Web-specific files
├── windows/                      # Windows-specific files
├── linux/                        # Linux-specific files
├── macos/                        # macOS-specific files
├── pubspec.yaml                  # Project configuration
└── README.md                     # This file
```

---

## 🎨 Design Highlights

### Color Palette
- **Primary Green:** #00A758 (TD Bank brand color)
- **Secondary Green:** #00B460
- **Light Green:** #5DD39E
- **Gradient Accents:** Dynamic gradients for cards and backgrounds

### Typography
- **Bold Headlines:** Montserrat-style weights
- **Body Text:** Clean, readable sans-serif
- **Monospace:** For account numbers and IDs

### Animations
- **Duration:** 300-1500ms for smooth transitions
- **Curves:** EaseIn, EaseOut, ElasticOut for natural motion
- **Types:** Fade, Slide, Scale, Rotate

---

## 🔄 Data Flow

1. **App Launch** → Load theme preferences → Show welcome screen
2. **View Accounts** → Load accounts.json → Display account cards
3. **Select Account** → Load transactions.json → Filter by account type → Show transactions
4. **View Transaction** → Generate detailed view → Show modal with all info
5. **Settings/Profile** → Navigate to respective screens → Manage preferences

---

## 🔐 Security Features (Simulated)

While this is a UI/UX demonstration app, it showcases the following security concepts:
- Biometric authentication UI
- Two-factor authentication setup
- PIN code management
- Session management
- Transaction alerts
- Login history tracking
- Trusted device management
- Suspicious activity reporting

---

## 🌐 Platform Support

| Platform | Status | Features |
|----------|--------|----------|
| Android | ✅ Full Support | All features |
| iOS | ✅ Full Support | All features |
| Web | ✅ Full Support | All features |
| Windows | ✅ Full Support | All features |
| Linux | ✅ Full Support | All features |
| macOS | ✅ Full Support | All features |

---

## 📱 Screenshots & Features Showcase

### Main Features:
- ✅ Beautiful animated welcome screen
- ✅ Dark mode / Light mode
- ✅ Multiple account management
- ✅ Transaction history with details
- ✅ User profile management
- ✅ Security & privacy controls
- ✅ Digital wallet integration UI
- ✅ Settings and preferences
- ✅ Real-time balance updates
- ✅ Transaction categorization
- ✅ Receipt download/share
- ✅ Responsive design

---

## 🔮 Future Enhancements (Planned)

- [ ] Backend integration with real banking APIs
- [ ] Actual biometric authentication
- [ ] Money transfer functionality
- [ ] Bill payment feature
- [ ] Investment portfolio tracking
- [ ] Budget tracking and analytics
- [ ] Export statements to PDF
- [ ] Multi-language support
- [ ] Push notifications
- [ ] Chat support
- [ ] Account linking
- [ ] Rewards program

---

## 👨‍💻 Developer Information

**Created by:** Ashanpreet Kaur  
**Email:** dhillonashan@gmail.com  
**Project Type:** Flutter Mobile Banking UI/UX Demo  
**Version:** 1.0.0  
**Last Updated:** November 11, 2025

---

## � Project Development Attribution

### **Original Work by Ashanpreet Kaur:**
- ✅ **Complete App Idea & Concept** - Original banking app concept and design
- ✅ **All Feature Implementation** - Every feature designed and implemented by me:
  - Welcome screen with animations and greetings
  - Account management system (Chequing, Savings, Credit Card)
  - Transaction history and detailed views
  - Dark mode / Light mode theme switching
  - Profile screen with personal information
  - Settings screen with all configurations
  - Security & Privacy controls
  - Digital wallet integration UI (Apple Wallet, Google Pay, Samsung Pay)
  - Bank information display
  - Notification system
  - All UI/UX design decisions
  - Color schemes and branding
  - All animations and transitions
  - Data structure and JSON implementation
  - Navigation flow
  - Complete app architecture
- ✅ **UI/UX Design** - All screen layouts, colors, gradients, card designs
- ✅ **Feature Planning** - Comprehensive feature set planning and execution
- ✅ **Data Modeling** - Account and transaction data structure
- ✅ **User Experience Flow** - Complete app navigation and user journey

### **AI Assistance (GitHub Copilot):**
- 🤖 **Code Error Fixes** - Helped debug and fix syntax/runtime errors
- 🤖 **Code Optimization** - Suggested minor code improvements and best practices
- 🤖 **Documentation** - Assisted in creating this comprehensive README file

**I, Ashanpreet Kaur, i did :**
- The entire app idea, concept, and feature set is my original work
- All features (profile, settings, dark mode, accounts, transactions, security, etc.) were designed and implemented by me
- The UI/UX design, color choices, animations, and user experience are my creative decisions
- AI tools were used only for fixing code errors, minor optimizations, and documentation assistance
- This project represents my own learning, coding skills, and creativity in Flutter development

**AI Role:** Limited to error correction and code refinement - NOT for idea generation or feature design

---

## �📝 License

This is a demonstration project created for educational and portfolio purposes. TD Bank Canada branding is used for illustrative purposes only.

---

## 🤝 Contributing

This is a personal project, but suggestions and feedback are welcome! Feel free to:
- Report bugs
- Suggest new features
- Improve documentation
- Enhance UI/UX

---

## 📞 Support & Contact

For any questions or issues:
- **Email:** dhillonashan@gmail.com
- **Project Issues:** Create an issue in the repository

---

## 🙏 Acknowledgments

- Flutter team for the amazing framework
- TD Bank Canada for design inspiration
- Material Design guidelines
- Flutter community for packages and support

---

## 📊 App Statistics

- **Lines of Code:** 3000+
- **Screens:** 6 main screens
- **Features:** 30+ features
- **Animations:** 15+ custom animations
- **Sample Transactions:** 50+ transactions
- **Accounts:** 3 account types
- **Development Time:** Comprehensive full-stack Flutter project

---

**Made with ❤️ using Flutter**
