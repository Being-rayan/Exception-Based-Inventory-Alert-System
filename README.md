# Exception-Based Inventory Alert System using SAP ABAP

This repository contains a GitHub-ready capstone implementation of an SAP ABAP inventory exception report. The project focuses on detecting abnormal inventory situations and displaying the results through an interactive ALV output.

The solution is designed for a training or capstone SAP system and implements a custom executable ABAP report for plant-wise and storage-location-wise inventory analysis.

**Suggested Repository Name:** `exception-based-inventory-alert-system-abap`

**Tagline:** `SAP ABAP inventory exception reporting with ALV-based alerts.`

---

# Project Overview

The Exception-Based Inventory Alert System is an SAP ABAP report that helps identify inventory issues such as understock, overstock, and no-movement risk.

The report reads material stock data by plant and storage location, applies user-defined threshold values, classifies inventory conditions, and displays the results in an ALV report. It also includes ABAP Unit tests for validating the core classification logic.

This repository improves the original PDF-based concept by providing an actual working ABAP implementation, structured documentation, sample scenarios, and deployment guidance.

---

# Key Features

- Reads material stock by plant and storage location
- Detects understock and overstock conditions using user-defined thresholds
- Identifies no-movement risk using latest material document posting dates
- Generates inventory action recommendations
- Displays output in an interactive ALV report
- Includes ABAP Unit tests for classification logic
- Provides structured documentation for overview, design, deployment, and testing
- Suitable for capstone submission, screenshots, and viva explanation

---

# Main SAP Object

```text
Report Name: ZINV_EXCEPTION_INVENTORY_ALERT
Object Type: Executable ABAP Report
```

---

# Alert Categories

The report classifies inventory records into the following categories:

- `UNDERSTOCK`
- `OVERSTOCK`
- `NO_MOVEMENT_RISK`
- `NORMAL`

---

# Functional Scope

The report supports:

- Plant-wise inventory analysis
- Storage-location-wise inventory analysis
- Material-level stock exception detection
- Threshold-based inventory classification
- No-movement risk identification
- ALV-based reporting
- Business-rule validation through ABAP Unit tests

---

# SAP Tables Used

| Table | Purpose |
|---|---|
| `MARA` | General material master data |
| `MAKT` | Material descriptions |
| `MARC` | Plant-specific material data |
| `MARD` | Storage-location stock data |
| `MSEG` | Material document item data |
| `MKPF` | Material document header data |

---

# Repository Structure

```text
Exception-Based-Inventory-Alert-System/
|- README.md
|- .gitignore
|- assets/
|  |- exports/
|  |  `- .gitkeep
|  `- screenshots/
|     `- README.md
|- docs/
|  |- 01-project-overview.md
|  |- 02-technical-design.md
|  |- 03-deployment-guide.md
|  |- 04-test-scenarios.md
|  |- 05-report-alignment.md
|  `- 06-github-upload-guide.md
|- samples/
|  `- demo_scenarios.csv
`- src/
   `- zinv_exception_inventory_alert.prog.abap
```

---

# Core Workflow

```text
User enters selection criteria
        |
ABAP report reads material and stock data
        |
Threshold rules are applied
        |
Inventory status is classified
        |
Recommendations are generated
        |
Results are displayed in ALV output
        |
ABAP Unit tests validate core logic
```

---

# Import And Run

Follow the deployment guide below to create and run the report in SAP GUI or ABAP Development Tools:

```text
docs/03-deployment-guide.md
```

Main source file:

```text
src/zinv_exception_inventory_alert.prog.abap
```

---

# Test Scenarios

Sample test scenarios are provided in:

```text
samples/demo_scenarios.csv
```

Detailed testing documentation is available in:

```text
docs/04-test-scenarios.md
```

---

# What This Project Demonstrates

- SAP ABAP report development
- Inventory exception detection logic
- ALV-based business reporting
- Material master and stock table usage
- Threshold-based decision rules
- No-movement risk analysis
- ABAP Unit testing
- Capstone-ready documentation and repository structure

---

# Improvements Over The Original PDF Concept

- Converts the PDF-only concept into an actual ABAP implementation
- Aligns the code logic with the project narrative
- Adds ABAP Unit coverage for the business-rule engine
- Separates documentation into overview, technical design, deployment, testing, and upload guidance
- Provides sample scenarios for explanation and validation
- Makes the project GitHub-ready and easier to evaluate

---

# Upload Workflow

Upload the complete project folder to GitHub:

```text
Exception-Based-Inventory-Alert-System
```

For academic or submission forms, create and upload a ZIP archive of the same folder.

---

# Important Note

This project is written to be realistic and defensible in a capstone or SAP training environment. Actual behavior may depend on the SAP system where the report is imported.

- Table availability and field behavior may differ between ECC and S/4HANA systems
- The no-movement logic uses `MSEG` and `MKPF`, which are common in classic ABAP training systems
- If the target system uses a different material document model, the latest-movement query may need adjustment

---

# Author

Rayan Qamar
