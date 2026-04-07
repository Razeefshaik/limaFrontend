# 🛡️ LIMA: Leave Information Management and Analysis System

<div align="center">
  <img src="https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white" alt="Flutter" />
  <img src="https://img.shields.io/badge/Spring_Boot-6DB33F?style=for-the-badge&logo=spring-boot&logoColor=white" alt="Spring Boot" />
  <img src="https://img.shields.io/badge/PostgreSQL-316192?style=for-the-badge&logo=postgresql&logoColor=white" alt="PostgreSQL" />
  <img src="https://img.shields.io/badge/Firebase-FFCA28?style=for-the-badge&logo=firebase&logoColor=white" alt="Firebase" />
</div>

<br>

**LIMA** is a mission-critical, enterprise-grade mobile application and backend system designed to digitize, automate, and streamline administrative workflows for defense sector organizations. 

Built to serve over **700+ active personnel**, LIMA provides a secure, role-based platform for hierarchical leave approvals, real-time health monitoring, personnel transfers, and advanced analytics—enabling commanding officers to maintain optimal unit readiness.

---

## 🎥 Project Demo & Walkthrough

**[Click here to watch the full Video Demo of LIMA](https://drive.google.com/file/d/1hh-rF_h6YgpS5LDDuVtQscuEVo5YE840/view?usp=drivesdk)**

*The video demonstrates the complete lifecycle of a leave request, hierarchical approvals (Sr JCO ➡️ BC), daily health reporting, and the emergency SOS alerting system.*

---

## 🏆 Real-World Impact & Recognition

LIMA is not just a side project; it was successfully deployed in a high-stakes, real-world environment. 

The project received an official **Letter of Appreciation** from the **Commanding Officer of the 155 Field Regiment (Indian Army)**, commending the application for:
> *"Expert insights and engaging discussions on cloud management, real-time analytics, and integration with HR systems... Your effort has made a meaningful impact and reflects your continued commitment to leveraging technology for organizational efficiency."*

---

## 📱 Application Interface

| Soldier Dashboard | Sr. JCO / Officer Dashboard | Analytics & Reports |
| :---: | :---: | :---: |
| <img src="https://i.imgur.com/J3hL5k7.png" width="250"> | <img src="https://i.imgur.com/O8tN2bW.png" width="250"> | <img src="https://i.imgur.com/g5Yqg8p.png" width="250"> |

*(Note: Replace the imgur links above with your high-res screenshots if needed)*

---

## ✨ Core Features & Workflows

LIMA operates on a strict **Role-Based Access Control (RBAC)** architecture, dynamically adapting the UI and permissions based on the user's rank (Pawns, Bishops, Knights, Rooks, Queens, Kings).

### 🪖 For Soldiers (Personnel)
* **Digital Leave Requests:** Submit leave applications specifying dates, reasons, and exact locations.
* **Real-Time Status Tracking:** Visually track the progress of the application up the chain of command.
* **Daily Health Reporting:** Once on leave, a "Submit Health Report" option automatically unlocks at `0001 HRS` daily, allowing personnel to submit "FIT/UNFIT" status reports.
* **Emergency SOS Alert:** A dedicated panic button that, upon confirmation, instantly bypasses standard routing and pushes high-priority emergency notifications to the Sr JCO and BC.

### 🦅 For Commanding Officers (Sr JCO, BC, BTY CDR, CO)
* **Hierarchical Leave Approval:** Requests flow automatically through the proper chain of command. Officers can approve, reject, and leave mandatory remarks.
* **Interposting (Personnel Transfer):** Authorized officers can seamlessly transfer personnel from one subunit to another, migrating their entire leave and health data securely.
* **Legacy Data Integration:** Manually enter historical leave records for newly onboarded personnel to maintain accurate annual balances.
* **Advanced Unit Analytics:**
  * **Leave Completion Reports:** Instantly filter personnel who have completed *N* days of leave.
  * **Overdue/Defaulter Reports:** Identify individuals who have not reported back or have not taken leave in the last *N* days.
  * **Health Dashboards:** View aggregated daily reports of total personnel on leave, total FIT, and total UNFIT/Not Reported.

---

## 🛠️ Technology Stack

### **Backend Architecture**
* **Framework:** Spring Boot 3 (Java 17)
* **Database:** PostgreSQL (Relational schema designed for complex hierarchical queries)
* **Security:** Spring Security + Stateless JWT (JSON Web Tokens)
* **Push Notifications:** Firebase Admin SDK (FCM) for real-time SOS and approval alerts.

### **Frontend Mobile Application**
* **Framework:** Flutter (Dart)
* **State Management:** Riverpod (Ensuring predictable state across complex user roles)
* **Networking:** HTTP package for REST API communication
* **Notifications:** `firebase_messaging` & `flutter_local_notifications`

---

## 🚀 Local Setup & Installation

Follow these steps to run LIMA locally for development or testing purposes.

### Prerequisites
* Java JDK 17+ & Maven/Gradle
* Flutter SDK (Latest Stable)
* PostgreSQL Database running locally
* Firebase Project (with Android/iOS apps registered)

### 1️⃣ Backend Setup
1. Clone the repository and navigate to the backend directory.
2. Open `src/main/resources/application.properties` and configure your database credentials:
   ```properties
   spring.datasource.url=jdbc:postgresql://localhost:5432/lima_db
   spring.datasource.username=YOUR_USERNAME
   spring.datasource.password=YOUR_PASSWORD
   jwt.secret=YOUR_SUPER_SECRET_KEY

   Add your firebase-adminsdk.json service account key to the resources folder and update the path in your properties file.

Run the Spring Boot application.

2️⃣ Frontend Setup
Navigate to the Flutter frontend directory.

Place your google-services.json (Android) or GoogleService-Info.plist (iOS) in their respective platform folders.

Update the BASE_URL in lib/core/utils/constants.dart to point to your backend:

Dart
// Use your local IP for physical device testing, or 10.0.2.2 for Android Emulator
const String BASE_URL = "[http://192.168.](http://192.168.)X.X:8080/api/v1"; 
Fetch dependencies:

Bash
flutter pub get
Run the application:

Bash
flutter run
<div align="center">
<i>Developed with focus, precision, and engineering rigor.</i>
</div>
