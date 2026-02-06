#!/bin/bash
set -e

echo "============================================"
echo "DATA IMPORTER ENTRYPOINT"
echo "============================================"

# Install system dependencies
echo "Installing system dependencies (curl, unzip, psycopg2 requirements)..."
apt-get update -y > /dev/null 2>&1
apt-get install -y curl unzip libpq-dev gcc > /dev/null 2>&1

# Install Python dependencies
echo "Installing Python dependencies (pandas, numpy, psycopg2)..."
pip install --no-cache-dir pandas numpy requests psycopg2-binary kaggle > /dev/null 2>&1

# Automated Data Acquisition
DATA_DIR="/data"

# Function to check if a file is a valid zip
is_valid_zip() {
    unzip -t "$1" > /dev/null 2>&1
}

# 1. Check for existing zip file in /data/
EXISTING_ZIP=$(find "$DATA_DIR" -maxdepth 1 -name "*.zip" | head -n 1)

if [ -n "$EXISTING_ZIP" ]; then
    echo "✓ Found local zip file: $EXISTING_ZIP"
    echo "Extracting..."
    if unzip -o "$EXISTING_ZIP" -d "$DATA_DIR/"; then
        echo "✓ Data extraction complete."
        # Optional: Rename extracted CSV to transactions_data.csv if needed, 
        # but the ETL script might need adjustment or we assume the zip contains the right filenames.
        # Based on previous file, expected is 'transactions_data.csv'
    else
        echo "❌ Error: Failed to extract local zip."
        exit 1
    fi

else
    echo "NO local zip file found. Attempting download..."
    
    # 2. Try Direct Download (User provided URL)
    # Note: This often requires auth, but we will try.
    DOWNLOAD_URL="https://www.kaggle.com/api/v1/datasets/download/computingvictor/transactions-fraud-datasets"
    echo "Attempting direct download from Kaggle API..."
    
    curl -L -o /tmp/data_archive.zip "$DOWNLOAD_URL"
    
    if is_valid_zip /tmp/data_archive.zip; then
        echo "✓ Direct download successful."
        unzip -o /tmp/data_archive.zip -d "$DATA_DIR/"
        rm /tmp/data_archive.zip
    else
        echo "⚠ Direct download failed. Removing invalid file."
        rm -f /tmp/data_archive.zip
        
        echo "❌ No Valid Data Source Found."
        echo "Please Manually download 'transactions-fraud-datasets.zip' from Kaggle and place it in the 'data/' folder."
        exit 1
    fi
fi

# Setup Dashboard
if [ "${AUTO_DASHBOARD}" = "true" ]; then
    echo "Waiting for Metabase to be ready..."
    while ! curl -s http://metabase:3000/api/health > /dev/null; do
        sleep 5
    done
    echo "✓ Metabase is accessible"
    
    echo "Setting up Metabase dashboard..."
    python /scripts/setup_dashboard.py
fi

# Run ETL if not already done
if [ "${AUTO_ETL}" = "true" ]; then
    echo "Starting ETL pipeline..."
    python /scripts/etl_main.py
fi

echo "============================================"
echo "ENTRYPOINT COMPLETE - Service remaining active"
echo "============================================"

# Keep container alive
tail -f /dev/null
