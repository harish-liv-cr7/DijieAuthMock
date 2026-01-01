# Logo Setup Instructions

## Adding the Official Dijie Logo

The app is configured to use the official Dijie logo during the success hold moment.

### Steps to Add Logo

1. **Download the logo**:
   - Go to: https://media.licdn.com/dms/image/v2/D560BAQGosfEEFzLZ_w/company-logo_200_200/company-logo_200_200/0/1739220304694/dijie_logo
   - Save it as `dijie_logo.png`

2. **Add to Xcode**:
   - Open the project in Xcode
   - Navigate to `Assets.xcassets`
   - You'll see `DijieLogo.imageset` folder
   - Drag `dijie_logo.png` into that folder
   - The Contents.json is already configured

3. **Verify**:
   - Build and run the app
   - Enter correct code
   - During the hold phase, the logo should fade in quietly below "Connected"

### Current Fallback

If the logo image is not available, the app uses the text wordmark:
```
dijie
```

This is styled with:
- 17pt medium weight
- 2pt letter tracking
- Tertiary text color
- Same fade-in timing

### Logo Rendering Specs

When you add the logo, it will render with:
- **Height**: 20pt (readable but quiet)
- **Opacity**: 70% during hold
- **Fade-in**: 300ms easeOut
- **Position**: Below "Connected" label
- **Timing**: Appears during hold phase (750ms duration)
- **Purpose**: Supporting signature, not marketing

The success glyph remains the hero - the logo is a quiet brand anchor.

