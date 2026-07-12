# ReUse-Closet - Phase 1: Authentication Module

## 1. Functional Requirements
- **FR1.1 - Email & Password Auth:** Users can register and log in using an email and password.
- **FR1.2 - Google Sign In:** Users can authenticate seamlessly using their Google account via OAuth.
- **FR1.3 - Email Verification:** Upon registration via email, users must verify their email before accessing the full app functionalities.
- **FR1.4 - Password Management:** Users can request a password reset link and reset their password using their registered email.
- **FR1.5 - Profile Completion:** New users must complete their profile (Full Name, Phone, City, Profile Image) before accessing the marketplace.
- **FR1.6 - Persistent Sessions:** Users remain logged in across app restarts until they explicitly sign out.

## 2. Firestore Schema

### Collection: `users`
- `uid` (String, Primary Key)
- `fullName` (String)
- `email` (String)
- `phone` (String, Optional)
- `city` (String)
- `profileImageUrl` (String)
- `isEmailVerified` (Boolean)
- `authProvider` (String - e.g., 'email', 'google')
- `createdAt` (Timestamp)
- `updatedAt` (Timestamp)

## 3. Folder Structure (Clean Architecture)
```text
lib/
 ┣ core/
 ┃ ┣ constants/
 ┃ ┣ errors/
 ┃ ┣ network/
 ┃ ┣ routes/
 ┃ ┣ theme/
 ┃ ┗ utils/
 ┣ features/
 ┃ ┗ auth/
 ┃   ┣ data/
 ┃   ┃ ┣ datasources/
 ┃   ┃ ┃ ┣ auth_remote_data_source.dart
 ┃   ┃ ┃ ┗ user_remote_data_source.dart
 ┃   ┃ ┣ models/
 ┃   ┃ ┃ ┗ user_model.dart
 ┃   ┃ ┗ repositories/
 ┃   ┃   ┗ auth_repository_impl.dart
 ┃   ┣ domain/
 ┃   ┃ ┣ entities/
 ┃   ┃ ┃ ┗ user.dart
 ┃   ┃ ┣ repositories/
 ┃   ┃ ┃ ┗ auth_repository.dart
 ┃   ┃ ┗ usecases/
 ┃   ┃   ┣ sign_in_with_email.dart
 ┃   ┃   ┣ sign_in_with_google.dart
 ┃   ┃   ┣ register_with_email.dart
 ┃   ┃   ┣ send_password_reset.dart
 ┃   ┃   ┣ verify_email.dart
 ┃   ┃   ┗ complete_user_profile.dart
 ┃   ┗ presentation/
 ┃     ┣ blocs/
 ┃     ┃ ┣ auth_bloc/
 ┃     ┃ ┣ login_cubit/
 ┃     ┃ ┣ register_cubit/
 ┃     ┃ ┗ profile_setup_cubit/
 ┃     ┣ pages/
 ┃     ┃ ┣ splash_screen.dart
 ┃     ┃ ┣ onboarding_screen.dart
 ┃     ┃ ┣ login_screen.dart
 ┃     ┃ ┣ register_screen.dart
 ┃     ┃ ┣ forgot_password_screen.dart
 ┃     ┃ ┣ email_verification_screen.dart
 ┃     ┃ ┗ complete_profile_screen.dart
 ┃     ┗ widgets/
 ┃       ┣ social_login_button.dart
 ┃       ┣ auth_text_field.dart
 ┃       ┗ image_picker_widget.dart
```

## 4. Cubits/BLoCs
- **AuthBloc:** Manages gloabl authentication state traversing through (`AuthInitial`, `Authenticated`, `Unauthenticated`, `AuthLoading`).
- **LoginCubit:** Manages login form states (email, password), loading state, and error handling for both Email and Google auth.
- **RegisterCubit:** Manages the registration form (email, password, confirm password) and handles loading/error states.
- **ProfileSetupCubit:** Manages the state for capturing the user's Full Name, Phone, City, and handling the profile image capture/upload tracking.

## 5. Repositories

### `AuthRepository` (Interface)
- `Future<Either<Failure, User>> signInWithEmail(String email, String password);`
- `Future<Either<Failure, User>> registerWithEmail(String email, String password);`
- `Future<Either<Failure, User>> signInWithGoogle();`
- `Future<Either<Failure, void>> resetPassword(String email);`
- `Future<Either<Failure, void>> sendEmailVerification();`
- `Future<Either<Failure, void>> signOut();`
- `Future<Either<Failure, User>> completeUserProfile(User updatedUser);`
- `Future<Either<Failure, String>> uploadProfileImage(File imageFile);`

## 6. Models

### `UserModel` 
Maps to the `users` Firestore collection and extends the `User` Domain entity.
Includes logic for `fromJson`, `toJson`.

## 7. Screen Navigation (User Flow)
1. **Splash Screen:** Checks `AuthBloc` state.
   - If *Unauthenticated* → routes to **Onboarding**.
   - If *Authenticated* (but no profile data) → routes to **Complete Profile**.
   - If *Authenticated* (with profile data) → routes to **Home** (Placeholder).
2. **Onboarding Screen:** User proceeds to **Login** or **Register**.
3. **Register Screen:** Success → routes to **Email Verification**.
4. **Email Verification:** User confirms email → proceeds to **Complete Profile**.
5. **Login Screen:** Success → checks if profile is completed. If not completed → **Complete Profile**, else → **Home**.
6. **Complete Profile:** User adds photo, name, phone, city → Success updates Firestore -> routes to **Home**.
7. **Forgot Password:** Triggered from Login → Email sent → redirects to Login.

## 8. UI Components
- **PrimaryButton:** Core solid color button with a loader state.
- **SecondaryButton:** Outline or Text button for secondary actions.
- **AuthTextField:** Standardized form fields with inline validation icons and obscure text toggle for passwords.
- **SocialLoginButton:** Button specifically styled for Google Sign-In with Google Logo.
- **ImagePickerWidget:** A tap-to-upload circular avatar component for profile setup.

## 9. Validation Rules
- **Email:** Standard email format checking (e.g., `^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$`).
- **Password:** Minimum 8 characters.
- **Confirm Password:** Must match Password field.
- **Full Name:** Cannot be empty, max 50 characters, only letters and spaces.
- **Phone:** Digits only, 10-14 characters depending on country code.
- **City:** Cannot be empty.
- **Profile Image:** Recommended but not strictly required (app will provide a default avatar if skipped).
