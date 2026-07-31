@echo off
echo ===================================================
echo Building Foody Production Web Release...
echo ===================================================
call flutter build web --release

echo ===================================================
echo Deploying Foody Web to Firebase Hosting...
echo ===================================================
call firebase deploy --only hosting

echo ===================================================
echo Deploying Payment Verification Cloud Functions...
echo ===================================================
call firebase deploy --only functions

echo ===================================================
echo Deployment Complete!
echo ===================================================
pause
