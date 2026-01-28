# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# Food Consumption Estimation Mobile Application

## 1. Project Overview

This project involves assisting SEG with the development of a mobile application that aims to estimate the percentage of food consumed by comparing before-and-after images of a meal.

The current implementation focuses on designing and developing the front-end user interface and interaction flow, which will serve as the foundation for future integration of image analysis functionality.

---

## 2. Project Objective

The main objective of the application is to:
- Estimate the percentage of food eaten by analysing before-and-after images of meals

At this stage, the project focuses on UI prototyping and user interaction rather than image processing or backend integration.

---

## 3. Technologies and Tools Used

### 3.1 Development Framework and Language
- **Flutter**  
  Used to build a cross-platform mobile application interface.

- **Dart**  
  Used as the primary programming language for application logic and UI behaviour.

### 3.2 UI Libraries
- **Material Design Widgets**  
  Used for overall application structure, layout, and navigation.

- **Cupertino Widgets**  
  Used to implement an iOS-style date picker for user input.

### 3.3 Development Tools
- **Android Studio**  
  Used as the integrated development environment (IDE) for Flutter development, emulator testing, and debugging.

- **Figma**  
  Used to design and prototype the user interface before implementation.

---

## 4. Application Features Implemented

### 4.1 Home Page
- Dashboard-style layout
- Navigation button to create a new entry

### 4.2 Create Entry Page
- Date selection using a modal bottom sheet and date picker
- Text input for entry title
- Dropdown selection for meal type
- Photo placeholder for future image upload functionality

---

## 5. Navigation and State Management

- Screen navigation is handled using Flutter’s built-in `Navigator` API.
- Local state management is implemented using `setState` to update the UI based on user interactions such as date selection and dropdown changes.

---

## 6. Current Limitations

- Image capture and image comparison functionality are not yet implemented
- No backend, database, or API integration at this stage
- User input is not persisted beyond the current session

---

## 7. Future Enhancements

Planned future improvements include:
- Image capture or image upload functionality
- Before-and-after image comparison
- Algorithm to estimate percentage of food consumed
- Data storage and result persistence

---

## 8. Conclusion

This project establishes a functional and responsive mobile UI that supports the intended workflow for food consumption estimation. The current implementation provides a solid foundation for future development phases involving image processing and data analysis.
