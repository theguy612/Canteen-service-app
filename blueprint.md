# Project Blueprint

## Overview

This document outlines the plan for creating a Flutter application that replicates the provided UI for a "Student Dashboard". The application will display a list of meals for the day, their status, and provide navigation options.

## Current Plan

### 4. Create Sign-Up Screen

The current goal is to create a new "Sign-Up" screen based on the provided image.

**Steps:**

1.  **Create a new file:**
    *   Create `lib/signup_screen.dart` to house the new UI.
2.  **Build the Sign-Up Screen UI:**
    *   Use a `Scaffold` with a light grey background.
    *   The body will contain a centered `Column` with the following widgets:
        *   An `Icon` of a crossed knife and spoon.
        *   A "Create Your Account" headline and a descriptive subtitle.
        *   `TextField` widgets for "Full Name", "Email ID", "Phone Number", and "Password".
        *   The password field will include a visibility toggle icon.
        *   A prominent, blue `ElevatedButton` for "Sign Up".
        *   A text link at the bottom for users to "Log In".
    *   Use appropriate `Padding` and `SizedBox` widgets for spacing.
3.  **Integrate the New Screen:**
    *   Set the `SignUpScreen` as the `home` widget in `MaterialApp` inside `lib/main.dart` to make it the default starting screen.
    *   Update the `LoginScreen` to navigate to the `SignUpScreen` when the "Sign Up" button is tapped.
4.  **Styling:**
    *   Match the fonts and colors (blue accent, grey background, dark text) from the image.
    *   Style the text fields to have a subtle border and hint text.

## Style, Design, and Features

*   **Color Palette:**
    *   Background: Light Grey
    *   Primary/Accent: Green (for buttons and links), Blue (for dashboard and sign-up)
    *   Card Background: White
    *   Text: Dark Grey/Black
*   **Typography:** A modern, clean sans-serif font ('Inter').
*   **Icons:** Material Design icons for password visibility and the main logo.
*   **Layout:** A centered, card-based layout for the login form and a centered column layout for the sign-up form.
*   **Components:**
    *   `AppBar`
    *   `Card`
    *   `ElevatedButton`
    *   `TextField`
    *   `BottomNavigationBar` (on dashboard)
    *   `Switch` (on dashboard)
*   **Navigation:**
    *   The application starts with the `SignUpScreen`.
    *   The `SignUpScreen` has a link to the `LoginScreen`.
    *   The `LoginScreen` has a link back to the `SignUpScreen`.
    *   The `LoginScreen` navigates to the `StudentDashboard` upon successful login.
