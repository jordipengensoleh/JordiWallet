@echo off
setlocal enabledelayedexpansion
title Building MyLocalWallet APK...
echo [1/6] Sinkronisasi asset HTML...
copy /Y "my_local_wallet.html" "android-src\assets\my_local_wallet.html" >nul

echo [2/6] Mengompilasi resource dengan aapt2...
".\build-tools\aapt2.exe" compile --dir "android-src\res" -o "android-src\compiled_res.zip" >nul
if %errorlevel% neq 0 ( echo Error pada aapt2 compile! & pause & exit /b %errorlevel% )

echo [3/6] Menghubungkan paket APK dasar...
".\build-tools\aapt2.exe" link "android-src\compiled_res.zip" -I ".\build-tools\android.jar" --manifest "android-src\AndroidManifest.xml" --java "android-src\src" -A "android-src\assets" -o "android-src\base.apk" --auto-add-overlay >nul
if %errorlevel% neq 0 ( echo Error pada aapt2 link! & pause & exit /b %errorlevel% )

echo [4/6] Mengompilasi kode Java...
set "JAVA_HOME=C:\Program Files\Microsoft\jdk-17.0.21.21-hotspot"
"%JAVA_HOME%\bin\javac.exe" -source 8 -target 8 -bootclasspath ".\build-tools\android.jar" -cp ".\build-tools\android.jar;.\android-src\src" -d "android-src\bin" "android-src\src\com\localwallet\app\*.java" >nul 2>&1

echo [5/6] Mengonversi ke Dalvik DEX...
"%JAVA_HOME%\bin\java.exe" -cp ".\build-tools\dx.jar" com.android.dx.command.Main --dex --output="android-src\classes.dex" "android-src\bin" >nul
if %errorlevel% neq 0 ( echo Error pada dx! & pause & exit /b %errorlevel% )

cd "android-src"
"%JAVA_HOME%\bin\jar.exe" uf "base.apk" "classes.dex" >nul
cd ..

echo [6/6] Zipalign dan Penandatanganan (Signing) APK...
"%JAVA_HOME%\bin\java.exe" -jar ".\build-tools\uber-apk-signer.jar" -a "android-src\base.apk" -o "output" --allowResign >nul
copy /Y "output\base-aligned-debugSigned.apk" "MyLocalWallet.apk" >nul

echo ========================================================
echo SUKSES! File APK telah dibuat: MyLocalWallet.apk
echo ========================================================
