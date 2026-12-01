# СӨХ Manager — Оршин суугчийн апп

Flutter customer app for residents. Residents can sign in with a phone verification code, phone and password, or email and password when a password is configured for their account.

- `POST /api/v1/auth/resident/request-otp`
- `POST /api/v1/auth/resident/verify-otp`
- `POST /api/v1/auth/resident/login`
- `POST /api/v1/auth/resident/login-phone`
- `POST /api/v1/auth/refresh`
- `POST /api/v1/auth/logout`
- `GET /api/v1/app/home`

## Run locally

Start the backend on port `4000`, then from this folder run:

```sh
flutter pub get
flutter run
```

The default API URL is `http://10.0.2.2:4000/api/v1` on Android emulators and `http://127.0.0.1:4000/api/v1` on iOS simulators. Set `API_BASE_URL` for a physical device or a deployed API:

```sh
flutter run --dart-define=API_BASE_URL=http://192.168.1.20:4000/api/v1
```

Replace the example LAN address with the computer running the backend. The phone and computer need to be on the same network.

The one-time code is sent to the phone number registered by the resident. With `OTP_DEV_MODE=true`, the backend returns a development code in the response and the app displays it. A real SMS provider is not configured yet. Resident sessions are stored in platform secure storage.

Seed credentials: `bold@gmail.com` or `99112233` / `Resident123!` for password login, or phone `99112233` for OTP. Other residents can continue to use phone OTP until a password is configured for their account. In debug builds, if the app cannot connect to the API during password login with the demo credentials, it opens the local demo resident (`Бат Болд`, 1-р орц, 12 тоот). Its dashboard uses sample data, is marked `ДЕМО`, and never calls the API. The offline fallback is unavailable in release builds.

The Android and iOS projects allow local HTTP traffic for development. Use an HTTPS API and remove the development cleartext networking exceptions before a production release.
