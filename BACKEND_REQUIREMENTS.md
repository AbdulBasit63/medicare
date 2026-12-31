# MediCare - Backend Requirements for Lab 14 (Firebase / API)

| Screen | Authentication | GET / Firebase read | POST / Firebase write |
|---|---|---|---|
| Splash | Check if a user is already signed in (auto-login) | - | - |
| Login | `signInWithEmailAndPassword` | Load user profile `users/{uid}` | - |
| Registration | `createUserWithEmailAndPassword` | - | Create `users/{uid}` (name, email) |
| Home Dashboard | Requires logged-in user | Read user's medicines (today's list, taken count, low-stock count) | - |
| Medicine List | Requires logged-in user | Read all `users/{uid}/medicines` | - |
| Add / Edit Medicine | Requires logged-in user | (Edit) read one medicine | Add (`add`) or update (`update`) a medicine document |
| Medicine Details | Requires logged-in user | Read one medicine | Update `isTaken`, `stock`; delete medicine |
| Daily Schedule | Requires logged-in user | Read medicines sorted by time | Update `isTaken` (swipe to mark) |
| Medicine History | Requires logged-in user | Read medicines / intake logs with filter | - |
| Calendar | Requires logged-in user | Read medicines for the selected date | - |
| Notifications & Refill | Requires logged-in user | Read medicines with `stock <= 10` and pending reminders | Update `stock` after refill |
| Profile / Edit Profile | Requires logged-in user | Read `users/{uid}` | Update `users/{uid}` (name, email, phone) |
| Logout | `signOut()` | - | - |

## Suggested Firestore structure
```
users/{uid}
  name, email, phone
users/{uid}/medicines/{medicineId}
  name, dose, type, time, instructions, stock, isTaken, createdAt
```

## Where to change the code (Clean Architecture)
- Create `MedicineFirebaseDataSource` implementing `MedicineLocalDataSource`
  (`getAll`, `add`, `update`, `delete`) and register it in `medicine_di.dart`.
  Repository, use cases, provider and screens stay the same.
- Replace `AuthProvider.login/register/logout` with Firebase Authentication calls.
- First screen to use real backend data: **Login/Registration**, then **Medicine List**.
