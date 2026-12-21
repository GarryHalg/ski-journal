#!/bin/bash
set -e

if [ ! -d ".git" ]; then
  echo "❌ Запусти скрипт в корне репозитория"
  exit 1
fi
PROJECT_DIR=$(pwd)
echo "📂 Корень: $PROJECT_DIR"

echo "📁 Создаём структуру..."
mkdir -p app/src/main/java/com/example/skijournal
mkdir -p app/src/main/res/layout
mkdir -p app/src/main/res/values
mkdir -p app/src/main/res/drawable
mkdir -p app/src/main/res/mipmap-anydpi-v26

touch app/src/main/AndroidManifest.xml
touch app/src/main/java/com/example/skijournal/SkiLog.kt
touch app/src/main/java/com/example/skijournal/SkiStorage.kt
touch app/src/main/java/com/example/skijournal/SkiAdapter.kt
touch app/src/main/java/com/example/skijournal/MainActivity.kt
touch app/src/main/java/com/example/skijournal/AddActivity.kt
touch app/src/main/res/layout/activity_main.xml
touch app/src/main/res/layout/activity_add.xml
touch app/src/main/res/layout/item_ski.xml
touch app/src/main/res/values/strings.xml
touch app/src/main/res/values/themes.xml
touch app/src/main/res/values/colors.xml
touch app/src/main/res/drawable/bg_gradient_main.xml
touch app/src/main/res/drawable/bg_card.xml
touch app/src/main/res/drawable/bg_button.xml
touch app/src/main/res/drawable/ic_launcher_foreground.xml
touch app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml

echo "⚙️ Настройки Gradle..."
cat > settings.gradle.kts <<'EOF'
pluginManagement {
    repositories { google(); mavenCentral(); gradlePluginPortal() }
}
dependencyResolutionManagement {
    repositoriesMode.set(RepositoriesMode.FAIL_ON_PROJECT_REPOS)
    repositories { google(); mavenCentral() }
}
rootProject.name = "SkiJournal"
include(":app")
EOF

cat > build.gradle.kts <<'EOF'
plugins {
    id("com.android.application") version "8.5.2" apply false
    id("org.jetbrains.kotlin.android") version "1.9.24" apply false
}
EOF

cat > gradle.properties <<'EOF'
org.gradle.jvmargs=-Xmx1536m -Dfile.encoding=UTF-8
org.gradle.parallel=false
org.gradle.workers.max=1
org.gradle.caching=false
android.useAndroidX=true
android.nonTransitiveRClass=true
kotlin.code.style=official
EOF

cat > app/build.gradle.kts <<'EOF'
plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
}
android {
    namespace = "com.example.skijournal"
    compileSdk = 34
    defaultConfig {
        applicationId = "com.example.skijournal"
        minSdk = 26
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }
    buildTypes { release { isMinifyEnabled = false } }
    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions { jvmTarget = "17" }
    applicationVariants.all {
        val variant = this
        variant.outputs.all {
            val output = this as com.android.build.gradle.internal.api.BaseVariantOutputImpl
            output.outputFileName = "SkiJournal-${variant.versionName}.apk"
        }
    }
}
dependencies {
    implementation("androidx.core:core-ktx:1.13.1")
    implementation("androidx.appcompat:appcompat:1.7.0")
    implementation("com.google.android.material:material:1.12.0")
    implementation("androidx.recyclerview:recyclerview:1.3.2")
}
EOF

echo "☕ Java 17 и Gradle 8.7..."
source "/usr/local/sdkman/bin/sdkman-init.sh"
if [ ! -d "/usr/local/sdkman/candidates/java/17.0.13-tem" ]; then
  yes n | sdk install java 17.0.13-tem
fi
sdk default java 17.0.13-tem
if [ ! -d "/usr/local/sdkman/candidates/gradle/8.7" ]; then
  yes n | sdk install gradle 8.7
fi
sdk default gradle 8.7

echo "🤖 Android SDK (5-15 минут)..."
export ANDROID_HOME=$HOME/android-sdk
mkdir -p "$ANDROID_HOME/cmdline-tools"
if [ ! -d "$ANDROID_HOME/cmdline-tools/latest/bin" ]; then
  cd /tmp
  wget -q https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip
  unzip -q -o commandlinetools-linux-11076708_latest.zip -d "$ANDROID_HOME/cmdline-tools"
  rm -rf "$ANDROID_HOME/cmdline-tools/latest"
  mv "$ANDROID_HOME/cmdline-tools/cmdline-tools" "$ANDROID_HOME/cmdline-tools/latest"
  cd "$PROJECT_DIR"
fi
yes | "$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" --licenses > /dev/null || true
"$ANDROID_HOME/cmdline-tools/latest/bin/sdkmanager" "platform-tools" "platforms;android-34" "build-tools;34.0.0"

cd "$PROJECT_DIR"
echo "sdk.dir=$ANDROID_HOME" > local.properties
if ! grep -q "ANDROID_HOME" ~/.bashrc; then
  echo 'export ANDROID_HOME=$HOME/android-sdk' >> ~/.bashrc
  echo 'export PATH=$PATH:$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools' >> ~/.bashrc
fi

echo ""
echo "✅ ВСЁ ГОТОВО!"
java -version
gradle -version | grep -E "Gradle|Launcher JVM"
cat local.properties
echo ""
echo "🎉 Напиши «готово» — перейдём к коду."
