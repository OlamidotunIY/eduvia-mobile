-include .env.firebase

ifeq ($(OS),Windows_NT)
ifneq ($(wildcard .env.firebase),)
ifeq ($(strip $(FIREBASE_PROJECT_ID)),)
$(shell powershell -NoProfile -Command "$$p='.env.firebase'; $$c=[System.IO.File]::ReadAllText($$p); if ($$c.Length -gt 0 -and [int][char]$$c[0] -eq 0xFEFF) { $$c=$$c.Substring(1) }; $$c=$$c -replace \"`r`n\",\"`n\"; [System.IO.File]::WriteAllText((Resolve-Path $$p).Path, $$c, [System.Text.UTF8Encoding]::new($$false))")
include .env.firebase
endif
endif
endif

APP_ENV ?= testing
API_BASE_URL ?= https://api.eduvia.name.ng
LOCAL_API_URL ?= https://api.eduvia.name.ng
GOOGLE_WEB_CLIENT_ID ?= 648812928641-434njirpiufp058512o0hbcc55qpc793.apps.googleusercontent.com
STRIPE_PUBLISHABLE_KEY ?=
BUMP ?= auto
BUMP_SCRIPT = powershell -NoProfile -ExecutionPolicy Bypass -File infrastructure/scripts/bump-version.ps1
SECRETS_SYNC = powershell -NoProfile -ExecutionPolicy Bypass -File infrastructure/scripts/sync-secrets.ps1 -Prefix /eduvia/eduvia-mobile -Region eu-north-1

ANDROID_APK ?= build/app/outputs/flutter-apk/app-release.apk
ANDROID_RELEASE_NOTES ?= Testing build deployed from local workstation

FIREBASE_SA_JSON := $(firstword $(wildcard infrastructure/firebase/*.json))
FIREBASE_CLI ?= npx -y firebase-tools@latest
FLUTTER ?= flutter
DART ?= dart

DART_DEFINES = --dart-define=APP_ENV=$(APP_ENV) --dart-define=API_BASE_URL=$(API_BASE_URL) --dart-define=GOOGLE_WEB_CLIENT_ID=$(GOOGLE_WEB_CLIENT_ID) --dart-define=STRIPE_PUBLISHABLE_KEY=$(STRIPE_PUBLISHABLE_KEY)
LOCAL_DART_DEFINES = --dart-define=APP_ENV=local --dart-define=API_BASE_URL=$(LOCAL_API_URL) --dart-define=GOOGLE_WEB_CLIENT_ID=$(GOOGLE_WEB_CLIENT_ID) --dart-define=STRIPE_PUBLISHABLE_KEY=$(STRIPE_PUBLISHABLE_KEY)

FIREBASE_DISTRIBUTE_FLAGS = --app "$(FIREBASE_ANDROID_APP_ID)"
ifneq ($(strip $(FIREBASE_TESTER_GROUPS)),)
FIREBASE_DISTRIBUTE_FLAGS += --groups "$(FIREBASE_TESTER_GROUPS)"
endif
ifneq ($(strip $(FIREBASE_TESTERS)),)
FIREBASE_DISTRIBUTE_FLAGS += --testers "$(FIREBASE_TESTERS)"
endif
ifneq ($(strip $(ANDROID_RELEASE_NOTES)),)
FIREBASE_DISTRIBUTE_FLAGS += --release-notes "$(ANDROID_RELEASE_NOTES)"
endif

ifeq ($(OS),Windows_NT)
	GRADLEW = gradlew.bat
	ifneq ($(strip $(FIREBASE_SA_JSON)),)
		FIREBASE_CMD = set "GOOGLE_APPLICATION_CREDENTIALS=$(abspath $(FIREBASE_SA_JSON))" && $(FIREBASE_CLI)
	else
		FIREBASE_CMD = $(FIREBASE_CLI)
	endif
else
	GRADLEW = ./gradlew
	ifneq ($(strip $(FIREBASE_SA_JSON)),)
		FIREBASE_CMD = GOOGLE_APPLICATION_CREDENTIALS="$(abspath $(FIREBASE_SA_JSON))" $(FIREBASE_CLI)
	else
		FIREBASE_CMD = $(FIREBASE_CLI)
	endif
endif

.PHONY: help setup-env analyze clean pub-get devices run-local run-testing build-apk build-apk-split install-android android-sha1 bump bump-patch bump-minor bump-major bump-build firebase-login firebase-check firebase-use firebase-fetch-config check-firebase-env distribute-only deploy-firebase push-secrets pull-secrets list-secrets

help:
	@echo "Eduvia Mobile (Android Testing and Firebase Distribution)"
	@echo "---------------------------------------------------------"
	@echo "  make setup-env             Create .env.firebase from .env.firebase.example if missing"
	@echo "  make devices               List connected Android devices and emulators"
	@echo "  make run-local             Run debug build on Android using LOCAL_API_URL ($(LOCAL_API_URL))"
	@echo "  make run-testing           Run release build on Android using API_BASE_URL ($(API_BASE_URL))"
	@echo "  make build-apk             Build Android release APK for testing distribution"
	@echo "  make build-apk-split       Build split-per-abi Android release APKs"
	@echo "  make install-android       Build release APK and install onto connected Android device"
	@echo "  make android-sha1          Print Android debug/release signing SHA-1 fingerprints"
	@echo "  make bump [BUMP=auto]      Bump version in pubspec.yaml (auto|major|minor|patch|build)"
	@echo "  make bump-patch|minor|major Force a patch, minor, or major version bump (+ build)"
	@echo "  make firebase-login        Sign in to Firebase CLI on this laptop"
	@echo "  make firebase-check        Verify Firebase auth, service account JSON, and .env.firebase"
	@echo "  make firebase-use          Select active Firebase project from .env.firebase"
	@echo "  make firebase-fetch-config Download android/app/google-services.json via Firebase CLI"
	@echo "  make deploy-firebase       Auto-bump version, build release APK, and upload to Firebase"
	@echo "  make distribute-only       Upload existing $(ANDROID_APK) without rebuilding or bumping"
	@echo "  make analyze               Run dart analyze across lib and test"
	@echo "  make clean                 Clean build artifacts and run flutter pub get"

setup-env:
ifeq ($(OS),Windows_NT)
	@if not exist .env.firebase (copy .env.firebase.example .env.firebase >nul && echo Created .env.firebase from .env.firebase.example) else (echo .env.firebase already exists)
else
	@if [ ! -f .env.firebase ]; then cp .env.firebase.example .env.firebase && echo "Created .env.firebase from .env.firebase.example"; else echo ".env.firebase already exists"; fi
endif

analyze:
	$(DART) analyze lib test

clean:
	$(FLUTTER) clean
	$(FLUTTER) pub get

pub-get:
	$(FLUTTER) pub get

devices:
	$(FLUTTER) devices

run-local:
	@echo "=> Launching Android debug build against $(LOCAL_API_URL)..."
	$(FLUTTER) run $(LOCAL_DART_DEFINES)

run-testing:
	@echo "=> Launching Android release build against $(API_BASE_URL)..."
	$(FLUTTER) run --release $(DART_DEFINES)

build-apk:
	@echo "=> Building Android release APK ($(APP_ENV) -> $(API_BASE_URL))..."
	$(FLUTTER) build apk --release $(DART_DEFINES)
	@echo "=> Built $(ANDROID_APK)"

build-apk-split:
	@echo "=> Building split-per-abi Android release APKs ($(APP_ENV) -> $(API_BASE_URL))..."
	$(FLUTTER) build apk --release --split-per-abi $(DART_DEFINES)

install-android: build-apk
	@echo "=> Installing release APK onto connected Android device..."
	$(FLUTTER) install --release

android-sha1:
	cd android && $(GRADLEW) signingReport

firebase-login:
	$(FIREBASE_CLI) login

firebase-check:
	@echo "=> Checking Firebase CLI..."
	@$(FIREBASE_CLI) --version
ifneq ($(strip $(FIREBASE_SA_JSON)),)
	@echo "=> Found service account JSON: $(FIREBASE_SA_JSON)"
else
	@echo "=> No service account JSON in infrastructure/firebase/*.json; checking CLI login..."
	@$(FIREBASE_CLI) login:list
endif
ifneq ($(wildcard .env.firebase),)
	@echo "=> Found .env.firebase (FIREBASE_PROJECT_ID=$(FIREBASE_PROJECT_ID), FIREBASE_ANDROID_APP_ID=$(FIREBASE_ANDROID_APP_ID))"
else
	@echo "=> Missing .env.firebase (run 'make setup-env' and fill in your Firebase IDs)"
endif

check-firebase-env:
	$(if $(wildcard .env.firebase),,$(error Missing .env.firebase. Run 'make setup-env' and fill in FIREBASE_PROJECT_ID and FIREBASE_ANDROID_APP_ID))
	$(if $(strip $(FIREBASE_PROJECT_ID)),,$(error FIREBASE_PROJECT_ID is empty in .env.firebase))
	$(if $(filter your-firebase-project-id,$(FIREBASE_PROJECT_ID)),$(error Replace placeholder FIREBASE_PROJECT_ID in .env.firebase))
	$(if $(strip $(FIREBASE_ANDROID_APP_ID)),,$(error FIREBASE_ANDROID_APP_ID is empty in .env.firebase))
	$(if $(filter 1:000000000000:android:0000000000000000,$(FIREBASE_ANDROID_APP_ID)),$(error Replace placeholder FIREBASE_ANDROID_APP_ID in .env.firebase))

firebase-use: check-firebase-env
	$(FIREBASE_CMD) use "$(FIREBASE_PROJECT_ID)"

firebase-fetch-config: check-firebase-env
	@echo "=> Downloading Android google-services.json for $(FIREBASE_ANDROID_APP_ID)..."
	$(FIREBASE_CMD) apps:sdkconfig ANDROID "$(FIREBASE_ANDROID_APP_ID)" --project "$(FIREBASE_PROJECT_ID)" -o android/app/google-services.json
	@echo "=> Saved android/app/google-services.json (gitignored)"

bump:
	$(BUMP_SCRIPT) -Mode $(BUMP)

bump-patch:
	$(BUMP_SCRIPT) -Mode patch

bump-minor:
	$(BUMP_SCRIPT) -Mode minor

bump-major:
	$(BUMP_SCRIPT) -Mode major

bump-build:
	$(BUMP_SCRIPT) -Mode build

distribute-only: check-firebase-env
	$(if $(wildcard $(ANDROID_APK)),,$(error APK not found at $(ANDROID_APK). Run 'make build-apk' or 'make deploy-firebase' first.))
	@echo "=> Uploading $(ANDROID_APK) to Firebase App Distribution..."
	$(FIREBASE_CMD) appdistribution:distribute "$(ANDROID_APK)" $(FIREBASE_DISTRIBUTE_FLAGS)

deploy-firebase: check-firebase-env
	$(BUMP_SCRIPT) -Mode $(BUMP)
	@echo "=> Building Android release APK ($(APP_ENV) -> $(API_BASE_URL))..."
	$(FLUTTER) build apk --release $(DART_DEFINES)
	@echo "=> Built $(ANDROID_APK)"
	@echo "=> Uploading $(ANDROID_APK) to Firebase App Distribution..."
	$(FIREBASE_CMD) appdistribution:distribute "$(ANDROID_APK)" $(FIREBASE_DISTRIBUTE_FLAGS)

push-secrets:
	$(SECRETS_SYNC) push

pull-secrets:
	$(SECRETS_SYNC) pull

list-secrets:
	$(SECRETS_SYNC) list
