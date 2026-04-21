# Technical Design

## Architecture

The implementation is intentionally simple and capstone-friendly:

- Selection screen gathers report filters and thresholds
- Repository layer reads stock and movement data
- Alert service applies business rules
- ALV view displays the final report

## Data Sources

### Core inventory

- `MARA`: material master
- `MARC`: plant-specific material data
- `MARD`: storage-location stock
- `MAKT`: material description

### Movement history

- `MSEG`: material document items
- `MKPF`: material document headers

Movement data is used only to derive the latest posting date for each material/plant/storage-location combination.

## Processing Flow

1. User enters filters and thresholds.
2. Program validates mandatory business rules.
3. Stock data is selected using Open SQL joins.
4. Latest movement dates are aggregated from document history.
5. Each stock line is classified:
   - `UNDERSTOCK` if stock is below minimum threshold
   - `OVERSTOCK` if stock is above maximum threshold
   - `NO_MOVEMENT_RISK` if stock exists but has not moved within the configured number of days
   - `NORMAL` otherwise
6. The output is rendered using `CL_SALV_TABLE`.

## Alert Logic

### Understock

Condition:

`LABST < P_MIN`

Meaning:

Available unrestricted stock is below the minimum threshold.

Action:

Reorder or replenish.

### Overstock

Condition:

`LABST > P_MAX`

Meaning:

Available unrestricted stock is above the maximum threshold.

Action:

Review and reduce excess inventory.

### No-Movement Risk

Condition:

- Stock exists
- Last posting date is older than the calculated cutoff date
- Days threshold is enabled

Meaning:

The material still has stock but has not moved recently.

Action:

Review demand, stock rotation, or disposal planning.

## SAP Documentation References

The implementation choices were checked against official SAP Help references:

- `SELECT-OPTIONS`: <https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-US/abapselect-options.htm>
- `SELECTION-SCREEN`: <https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-US/abapselection-screen.htm>
- `IN @range_tab` behavior in ABAP SQL: <https://help.sap.com/doc/abapdocu_latest_index_htm/latest/en-US/abenwhere_logexp_seltab.htm>
- Aggregate expressions such as `MAX(...)`: <https://help.sap.com/doc/abapdocu_751_index_htm/7.51/en-us/abapselect_aggregate.htm>
- ALV Object Model overview: <https://help.sap.com/saphelp_em92/helpdata/en/4e/c38f8788d22b90e10000000a42189d/content.htm>
- ALV display types and `CL_SALV_TABLE=>FACTORY`: <https://help.sap.com/saphelp_autoid2007/helpdata/en/2d/58b5403fd63426e10000000a1550b0/content.htm>
- ABAP Unit overview: <https://help.sap.com/docs/ABAP_PLATFORM_NEW/ba879a6e2ea04d9bb94c7ccd7cdac446/491cfd8926bc14cde10000000a42189b.html>

## Design Tradeoffs

- The report uses a classic executable program rather than a module pool or RAP app because the capstone scope is a custom ALV report.
- The classification engine is isolated from database access so the business rules can be unit-tested.
- The no-movement query is useful for the project narrative, but it is also the part most likely to require adaptation across SAP landscapes.

