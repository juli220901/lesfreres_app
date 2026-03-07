#!/usr/bin/env python3
"""
migrate_to_firebase.py

One-time migration script to upload existing LesFreres product/bead data
from local JSON files and images to Firebase Firestore + Storage.

Requirements:
    pip install firebase-admin

Usage:
    1. Download a service account key from Firebase Console:
       Project Settings → Service Accounts → Generate New Private Key
    2. Save it as 'serviceAccountKey.json' in this directory (or adjust the path below)
    3. Run:
       python3 migrate_to_firebase.py

This script will:
    - Upload all product images to Firebase Storage (products/)
    - Upload all bead images to Firebase Storage (beads/)
    - Upload all bead group images to Firebase Storage (beadGroups/)
    - Create Firestore documents in 'products', 'beads', 'beadGroups' collections
    - Create config/catalogVersion document with version: 1
"""

import json
import os
import sys
import mimetypes

import firebase_admin
from firebase_admin import credentials, firestore, storage

# ──────────────────────────────────────────────────────────
# CONFIGURATION — Adjust these paths to match your setup
# ──────────────────────────────────────────────────────────

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
PROJECT_ROOT = os.path.dirname(SCRIPT_DIR)
RESOURCES_DIR = os.path.join(PROJECT_ROOT, "Lesfreres", "Resources")

# JSON data files
PRODUCTS_JSON = os.path.join(RESOURCES_DIR, "produkte.json")
BEADS_JSON = os.path.join(RESOURCES_DIR, "perlen.json")
BEAD_GROUPS_JSON = os.path.join(RESOURCES_DIR, "gruppen.json")

# Image directories
PRODUCT_IMAGES_DIR = os.path.join(RESOURCES_DIR, "images", "produkte")
BEAD_IMAGES_DIR = os.path.join(RESOURCES_DIR, "images", "perlen")
BEAD_GROUP_IMAGES_DIR = os.path.join(RESOURCES_DIR, "images", "perlen", "gruppen")

# Firebase service account key path
SERVICE_ACCOUNT_KEY = os.path.join(SCRIPT_DIR, "serviceAccountKey.json")

# Your Firebase Storage bucket name (found in Firebase Console → Storage)
# Format: "your-project-id.appspot.com" or "your-project-id.firebasestorage.app"
STORAGE_BUCKET = None  # Will be auto-detected from service account if None


def init_firebase():
    """Initialize Firebase Admin SDK."""
    if not os.path.exists(SERVICE_ACCOUNT_KEY):
        print(f"❌ Service account key not found at: {SERVICE_ACCOUNT_KEY}")
        print("   Download it from Firebase Console:")
        print("   Project Settings → Service Accounts → Generate New Private Key")
        sys.exit(1)

    cred = credentials.Certificate(SERVICE_ACCOUNT_KEY)

    # Auto-detect bucket from project ID
    with open(SERVICE_ACCOUNT_KEY) as f:
        sa_data = json.load(f)
    project_id = sa_data.get("project_id", "")

    bucket_name = STORAGE_BUCKET or f"{project_id}.firebasestorage.app"

    firebase_admin.initialize_app(cred, {
        "storageBucket": bucket_name,
    })

    print(f"✅ Firebase initialized (project: {project_id}, bucket: {bucket_name})")
    return firestore.client(), storage.bucket()


def get_content_type(filename):
    """Get MIME type for a file."""
    mime, _ = mimetypes.guess_type(filename)
    return mime or "application/octet-stream"


def upload_images(bucket, local_dir, storage_folder):
    """Upload all images from a local directory to Firebase Storage."""
    if not os.path.exists(local_dir):
        print(f"⚠️  Image directory not found: {local_dir}")
        return set()

    uploaded = set()
    files = [f for f in os.listdir(local_dir) if os.path.isfile(os.path.join(local_dir, f))]
    image_files = [f for f in files if f.lower().endswith(
        (".png", ".jpg", ".jpeg", ".webp", ".gif")
    )]

    print(f"\n📸 Uploading {len(image_files)} images to Storage/{storage_folder}/...")

    for i, filename in enumerate(image_files):
        local_path = os.path.join(local_dir, filename)
        storage_path = f"{storage_folder}/{filename}"

        blob = bucket.blob(storage_path)

        # Skip if already uploaded
        if blob.exists():
            uploaded.add(filename)
            continue

        content_type = get_content_type(filename)
        blob.upload_from_filename(local_path, content_type=content_type)
        blob.make_public()  # Make publicly accessible
        uploaded.add(filename)

        if (i + 1) % 10 == 0 or i == len(image_files) - 1:
            print(f"   Uploaded {i + 1}/{len(image_files)}: {filename}")

    print(f"   ✅ {len(uploaded)} images in Storage/{storage_folder}/")
    return uploaded


def upload_products(db, bucket):
    """Upload product data to Firestore and images to Storage."""
    with open(PRODUCTS_JSON, "r", encoding="utf-8") as f:
        products = json.load(f)

    # Upload product images
    upload_images(bucket, PRODUCT_IMAGES_DIR, "products")

    print(f"\n📝 Creating {len(products)} product documents in Firestore...")

    for i, product in enumerate(products):
        # Use the product name as document ID (sanitized)
        doc_id = str(int(product.get("id", i)))

        # The product data matches the Firestore structure exactly
        db.collection("products").document(doc_id).set(product)

        if (i + 1) % 10 == 0 or i == len(products) - 1:
            print(f"   Created {i + 1}/{len(products)}: {product.get('name', 'unnamed')}")

    print(f"   ✅ {len(products)} products in Firestore")


def upload_beads(db, bucket):
    """Upload bead data to Firestore and images to Storage."""
    with open(BEADS_JSON, "r", encoding="utf-8") as f:
        beads = json.load(f)

    # Upload bead images
    upload_images(bucket, BEAD_IMAGES_DIR, "beads")

    print(f"\n📝 Creating {len(beads)} bead documents in Firestore...")

    for i, bead in enumerate(beads):
        # Use the bead name as document ID
        doc_id = bead.get("name", f"bead_{i}")

        db.collection("beads").document(doc_id).set(bead)

        if (i + 1) % 10 == 0 or i == len(beads) - 1:
            print(f"   Created {i + 1}/{len(beads)}: {bead.get('name', 'unnamed')}")

    print(f"   ✅ {len(beads)} beads in Firestore")


def upload_bead_groups(db, bucket):
    """Upload bead group data to Firestore and images to Storage."""
    with open(BEAD_GROUPS_JSON, "r", encoding="utf-8") as f:
        groups = json.load(f)

    # Upload group images
    upload_images(bucket, BEAD_GROUP_IMAGES_DIR, "beadGroups")

    print(f"\n📝 Creating {len(groups)} bead group documents in Firestore...")

    for i, group in enumerate(groups):
        doc_id = group.get("name", f"group_{i}")

        db.collection("beadGroups").document(doc_id).set(group)

        if (i + 1) % 10 == 0 or i == len(groups) - 1:
            print(f"   Created {i + 1}/{len(groups)}: {group.get('name', 'unnamed')}")

    print(f"   ✅ {len(groups)} bead groups in Firestore")


def set_catalog_version(db, version=1):
    """Set the catalog version in Firestore config."""
    db.collection("config").document("catalogVersion").set({
        "version": version,
    })
    print(f"\n✅ Catalog version set to {version}")


def main():
    print("=" * 60)
    print("  LesFreres → Firebase Migration Script")
    print("=" * 60)

    # Verify JSON files exist
    for path, name in [
        (PRODUCTS_JSON, "produkte.json"),
        (BEADS_JSON, "perlen.json"),
        (BEAD_GROUPS_JSON, "gruppen.json"),
    ]:
        if not os.path.exists(path):
            print(f"❌ {name} not found at: {path}")
            sys.exit(1)
        print(f"✅ Found {name}")

    # Initialize Firebase
    db, bucket = init_firebase()

    # Upload everything
    upload_products(db, bucket)
    upload_beads(db, bucket)
    upload_bead_groups(db, bucket)
    set_catalog_version(db, version=1)

    print("\n" + "=" * 60)
    print("  ✅ Migration complete!")
    print("=" * 60)
    print(f"\nFirestore collections created:")
    print(f"  • products")
    print(f"  • beads")
    print(f"  • beadGroups")
    print(f"  • config/catalogVersion (version: 1)")
    print(f"\nStorage folders created:")
    print(f"  • products/")
    print(f"  • beads/")
    print(f"  • beadGroups/")
    print(f"\nNext steps:")
    print(f"  1. Verify data in Firebase Console")
    print(f"  2. Build and run the iOS app")
    print(f"  3. When you update products, bump version in config/catalogVersion")


if __name__ == "__main__":
    main()
