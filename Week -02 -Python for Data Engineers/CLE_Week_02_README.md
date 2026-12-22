# CLE Week 02 - Python and Data Processing

**Celebal Learning Engagement (CLE)**  
**Name:** Labhade Siddharth Popat  
**Domain:** Big Data & EDW  
**Mentor:** Kunal Kelkar  
**College:** Sanjivani College Of Engineering, Kopargaon

## Objective

Read and compare CSV, JSON and Parquet formats, clean and transform taxi data with Pandas, extract a public REST API response and build a reusable Python pipeline with logging and exception handling.

## Tools and data

- Python 3.12.2, VS Code, Pandas 3.1.2, PyArrow 27.0.0, Requests 2.34.2 (as shown in the local environment).
- [NYC Open Data - 2025 Yellow Taxi Trip Data](https://data.cityofnewyork.us/Transportation/2025-Yellow-Taxi-Trip-Data/irx2-vgm4).
- [CSV sample (50,000-row request)](https://data.cityofnewyork.us/resource/irx2-vgm4.csv?$limit=50000).
- [REST API endpoint](https://data.cityofnewyork.us/resource/irx2-vgm4.json?$limit=100).

The CSV used locally had 50,000 records and 21 columns. Week 01's MySQL sample had 49,919 records; the source CSV has 81 missing values in several optional fields, but the cause of the MySQL count difference has not been verified.

## Project structure

```text
Week 2 - Python and Data Processing/
  data/
    irx2-vgm4.csv                # supply your local dataset
  src/
    01_read_formats.py
    02_clean_data.py
    03_api_extraction.py
    04_data_pipeline.py
  output/                        # generated data
  logs/                          # generated pipeline logs
  requirements.txt
  .gitignore
  README.md
```

## Installation and execution

In PowerShell, from the project root:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt

# Put the original irx2-vgm4.csv in data/ before running.
python src/01_read_formats.py
python src/02_clean_data.py
python src/03_api_extraction.py
python src/04_data_pipeline.py

# Intentional failure to demonstrate error handling.
python src/04_data_pipeline.py --input data/missing.csv

Get-Content logs/pipeline.log -Tail 35
```

The dependency list pins the three libraries visible in the setup screenshot rather than claiming to reproduce the full local pip freeze. The original CSV and generated outputs are not bundled with this source-only project ZIP; run the scripts locally to regenerate them. Internet access is required for the API requests.

## Task 1 - Read and compare file formats

Read the CSV using Pandas, generated JSON and Parquet versions of the same sample, read them back and validated the matching dimensions.

| Format | Rows | Columns | Observed size |
|---|---:|---:|---:|
| CSV | 50,000 | 21 | 7.55 MB |
| JSON | 50,000 | 21 | 32.16 MB |
| Parquet | 50,000 | 21 | 1.02 MB |

The script calculated sizes using 1024² bytes; these are binary MB (MiB), displayed as MB in the terminal. Parquet was about 86.5% smaller than CSV for this sample. Matching shape alone is not a full equality check across formats.

The demonstrated Task 1 used `convert_dates=False`, which raised a non-fatal deprecation warning in Pandas 3.1.2. The provided script keeps the demonstrated argument. If needed, use the suggested replacement `dtype=False` and rerun to verify.

## Task 2 - Data cleaning and transformation

- Standardized column names.
- Checked nulls and removed exact duplicates (0).
- Converted pickup/drop-off strings to datetime; rejected records missing essential fields (0).
- Filled missing categorical values in `store_and_fwd_flag` (81) and `request_source` (50,000) with Unknown.
- Preserved 81 missing values in each optional field: passenger_count, ratecodeid, congestion_surcharge, airport_fee. Unknown numeric values were not assumed to be zero.
- Created `pickup_date` and `trip_duration_minutes`.
- Reported 1,338 negative fares and 0 negative trip durations; negative fares were retained for investigation.
- Saved and read back the cleaned Parquet file.

Final dataset: **50,000 records and 23 columns**.

## Task 3 - REST API

- Requested 100 records from the public NYC Open Data endpoint with a 60-second timeout.
- Verified HTTP 200 and 100 returned records / 20 columns in the DataFrame.
- Saved the unmodified JSON response and checked the record count after re-reading.
- The API response did not necessarily include all fields of the CSV; the observed shape was 100 x 20.

## Task 4 - Reusable pipeline

Functions: setup_logging, load_data, clean_data, save_parquet, fetch_api_data, save_json and run_pipeline.

The local run processed 50,000 input records to 50,000 cleaned records and retrieved 100 API records. Both saved files passed the validations. A separate deliberate missing-file run raised FileNotFoundError, logged the traceback and stopped with a nonzero exit status before saving data. The log retained both successful and failed runs. This pipeline can be refactored into modules for Week 04.

## Generated files

| File | Purpose |
|---|---|
| output/taxi_trips_raw.json | Raw data in JSON |
| output/taxi_trips_raw.parquet | Raw data in Parquet |
| output/taxi_trips_cleaned.parquet | Cleaned 50,000 x 23 dataset |
| output/taxi_api_data.json | Public API response |
| output/taxi_trips_pipeline.parquet | Pipeline-cleaned dataset |
| output/taxi_api_pipeline.json | Pipeline API response |
| logs/pipeline.log | Logs and error trace |

Validation results in this README come from the actual local execution screenshots. Source files in the ZIP reconstruct the code supplied during the assignment; the original local files themselves were not uploaded.

## Submission links

- [GitHub repository](https://github.com/Siddharth-Labhade111/CLE)
- [Google Drive folder](https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing)
