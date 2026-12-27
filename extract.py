import requests
import zipfile
import io
import os
import shutil
import pandas as pd

# Dataset download URL
url = "https://www.kaggle.com/api/v1/datasets/download/rohitsahoo/sales-forecasting"

# Custom directory
folder = "./data"
os.makedirs(folder, exist_ok=True)

# Download dataset
response = requests.get(url)

if response.status_code == 200:
    with zipfile.ZipFile(io.BytesIO(response.content)) as z:
        # Find CSV file
        csv_files = [f for f in z.namelist() if f.endswith(".csv")]

        if csv_files:
            # Extract first CSV
            with z.open(csv_files[0]) as source:
                with open(os.path.join(folder, "raw.csv"), "wb") as target:
                    shutil.copyfileobj(source, target)

            print("Download successful! Saved as raw.csv")
        else:
            print("No CSV file found in dataset.")
else:
    print("Download failed:", response.status_code)

# Read dataset
df = pd.read_csv('data/raw.csv')

