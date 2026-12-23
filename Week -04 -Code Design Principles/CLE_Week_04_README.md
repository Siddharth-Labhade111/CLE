# CLE Week 04 - Code Design Principles

**Program:** Celebal Learning Engagement (CLE)  
**Domain:** Big Data & EDW  
**Participant:** Labhade Siddharth Popat  
**College:** Sanjivani College of Engineering, Kopargaon  
**Mentor:** Kunal Kelkar

## Assignment objective

Refactor the Week 02 NYC Taxi data processing script into a modular, reusable and maintainable Python data pipeline. Apply the Single Responsibility Principle (SRP), DRY, type hints, docstrings, configuration management, logging, exception handling, automated testing and consistent formatting.

## Project structure

The runnable files should be placed together as shown below.

```text
Week 04/
├── data/
│   └── irx2-vgm4.csv
├── src/
│   ├── __init__.py
│   ├── config.py
│   ├── ingestion.py
│   ├── transformation.py
│   ├── validation.py
│   ├── storage.py
│   └── pipeline.py
├── tests/
│   └── test_pipeline.py
├── config.json
├── main.py
├── pyproject.toml
├── requirements.txt
└── README.md
```

The pipeline creates the output and logs directories automatically.

## Dataset and dependencies

- NYC Taxi trip CSV: `data/irx2-vgm4.csv` (50,000 records, 21 columns)
- NYC Open Data API: https://data.cityofnewyork.us/resource/irx2-vgm4.json
- Python 3.12.2; pandas, pyarrow, requests, pytest and ruff
- VS Code and Windows PowerShell

## Setup and execution

Open a PowerShell terminal from the project folder.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
python main.py
```

Place the dataset in the data folder before execution. The default run uses the live NYC Open Data API and requires internet access.

To select an alternate input or configuration:

```powershell
python main.py --input data/irx2-vgm4.csv
python main.py --config config.json
```

Configuration is stored in `config.json`. The supported environment variable overrides are `CLE_INPUT_PATH`, `CLE_API_URL`, `CLE_API_LIMIT` and `CLE_API_TIMEOUT`. For example:

```powershell
$env:CLE_API_LIMIT = "50"
python main.py
Remove-Item Env:CLE_API_LIMIT
```

This optional run would change the API output to the requested limit; the documented final run used 100.

## Modules and code design

| Module | Responsibility |
| --- | --- |
| config.py | Load JSON settings and environment overrides into a configuration dataclass |
| ingestion.py | Load the CSV and fetch the REST API response |
| transformation.py | Remove duplicates and missing essential records; convert datetimes; fill missing categorical values; derive pickup date and trip duration |
| validation.py | Validate required columns, nonempty input, essential nulls, duplicates, timestamp types and nonnegative durations |
| storage.py | Save and read back Parquet and JSON files |
| pipeline.py | Orchestrate the data processing steps |
| main.py | CLI entry point, logging setup and exception handling |
| tests/test_pipeline.py | Automated unit tests using reusable fixtures and a mocked API |

Negative fares are identified and retained rather than automatically removed. Missing optional numeric values are preserved. Negative trip durations are rejected at validation. The original DataFrame is copied before transformation.

## Generated outputs

| File | Description |
| --- | --- |
| output/taxi_trips_refactored.parquet | Cleaned taxi trips |
| output/taxi_api_refactored.json | Raw REST API response |
| logs/pipeline.log | Pipeline execution information and error details |

The Parquet read-back check validates row/column counts and column names, not every value. The JSON read-back check compares the complete list of records.

## Error handling demonstration

```powershell
python main.py --input data/missing.csv
echo $LASTEXITCODE
Get-Content logs/pipeline.log -Tail 20
```

Expected result: FileNotFoundError is logged and the program returns exit code 1. This is an intentional failure test.

## Automated testing and code quality

```powershell
python -m pytest tests -v
python -m ruff check src tests main.py
python -m ruff format --check src tests main.py
```

The ten tests cover duplicate removal, missing essential values, invalid timestamps, missing categorical values, derived columns, retained negative fares, rejection of negative durations, missing required columns, missing CSV and mocked API extraction.

## Verified execution results

| Measure | Result |
| --- | ---: |
| Input records | 50,000 |
| Input columns | 21 |
| Exact duplicates removed | 0 |
| Incomplete essential records removed | 0 |
| Negative fares identified | 1,338 |
| Negative durations identified | 0 |
| Cleaned records | 50,000 |
| Cleaned columns | 23 |
| API status | HTTP 200 |
| API records | 100 |
| Data validation checks | 6 passed |
| Output read-back checks | 2 passed |
| Unit tests | 10 passed before and after formatting |
| Initial Ruff lint issues | 1 |
| Remaining Ruff lint issues | 0 |
| Python files verified as formatted | 9 |

The code quality checks are not a guarantee of comprehensive test coverage or full SOLID compliance. The results reflect the demonstrated dataset and test cases.

## Submission

The practical implementation is complete. Save the report, evidence PDF and actual source files in the Week 04 folder of the existing CLE repository. Use a feature branch and pull request; upload and merge are pending at the time of documentation.

## Sources

- CLE repository: https://github.com/Siddharth-Labhade111/CLE
- Assignment files: https://drive.google.com/drive/folders/1QfuSvotSKnZbFCYdl1JrbPoJ-paAvnDD?usp=sharing
- NYC Open Data API: https://data.cityofnewyork.us/resource/irx2-vgm4.json
