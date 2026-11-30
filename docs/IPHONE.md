# Installing on an iPhone

A free Apple ID is enough. Apps signed this way expire after 7 days: run the script again to renew them. Your data stays on the phone.

1. **Sign in to Xcode.** Open Xcode > Settings > Accounts, click +, choose Apple ID. Select the account, then Manage Certificates > + > Apple Development.
2. **Connect the iPhone.** Use a cable, unlock the phone and tap *Trust*. On the iPhone, turn on Settings > Privacy & Security > Developer Mode. The phone restarts.
3. **Build and install.** Run this from the repository:
   ```sh
   tools/iphone.sh
   ```
   - The first time, the script reads the team from the certificate (or asks for it) and picks a unique bundle id.
   - It saves both in `app/ios/Flutter/Signing.xcconfig`, which is not in git.
4. **Trust the developer.** On the iPhone, open Settings > General > VPN & Device Management, choose the Apple Development profile and tap *Trust*. Then open Chronicles.

## Notes

- **Updates.** Run `tools/iphone.sh` again with the phone connected. The app is replaced in place, so its settings and linked accounts stay. Trusting the developer is needed only the first time.
- **Release build.** The simulated printer and the debug shortcuts are not in it. Pair the real printer from the setup.
- **Wireless updates.** In Xcode, open Window > Devices and Simulators, select the iPhone and tick *Connect via network*. Later runs then work without the cable, on the same Wi-Fi.
- **Starting over.** `tools/iphone.sh --reset` forgets the saved team and bundle id.
- **Google and Microsoft sign-in** need their own client ids, see [ACCOUNTS.md](ACCOUNTS.md).
