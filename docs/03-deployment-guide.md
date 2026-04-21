# Deployment Guide

## Recommended SAP Object Name

Create the report with this name:

`ZINV_EXCEPTION_INVENTORY_ALERT`

## Option 1: SAP GUI via SE38

1. Open transaction `SE38`.
2. Create report `ZINV_EXCEPTION_INVENTORY_ALERT`.
3. Copy the contents of [src/zinv_exception_inventory_alert.prog.abap](../src/zinv_exception_inventory_alert.prog.abap) into the editor.
4. Save in a local package or assigned development package.
5. Activate the report.
6. Execute the report.

## Option 2: ABAP Development Tools (ADT)

1. Open your ABAP project in Eclipse.
2. Create a new executable program with the same name.
3. Paste the source from the repository file.
4. Activate.
5. Run as ABAP application.

## Selection Screen Inputs

- `S_MATNR`: Optional material range
- `S_WERKS`: Plant range, mandatory
- `S_LGORT`: Optional storage location range
- `P_LANGU`: Language for material descriptions
- `P_MIN`: Minimum threshold
- `P_MAX`: Maximum threshold
- `P_DAYS`: Days without movement before a no-movement alert is raised

## Example Run

Recommended values for a demo:

- Plant: `1000`
- Storage Location: `0001`
- Minimum Threshold: `10`
- Maximum Threshold: `500`
- No-Movement Days: `90`

## Screenshots You Should Capture After Import

The PDF currently uses unrelated screenshots. Replace them with actual screenshots from your SAP system:

1. Selection screen with plant, storage location, thresholds
2. ALV output showing `UNDERSTOCK`
3. ALV output showing `OVERSTOCK`
4. ALV output showing `NO_MOVEMENT_RISK`

## If the Last-Movement Query Needs Adjustment

If your system behaves differently for material document history:

- Keep the core stock query unchanged
- Check whether `MSEG` and `MKPF` are available and readable
- If your environment uses a different source for stock movement history, adapt only method `GET_LAST_MOVEMENT`

The rest of the report structure can stay the same.

