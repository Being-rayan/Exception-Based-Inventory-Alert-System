REPORT zinv_exception_inventory_alert.

TABLES: mara,
        marc,
        mard,
        makt.

TYPE-POOLS: icon.

CONSTANTS: c_alert_understock TYPE char20 VALUE 'UNDERSTOCK',
           c_alert_overstock  TYPE char20 VALUE 'OVERSTOCK',
           c_alert_nomove     TYPE char20 VALUE 'NO_MOVEMENT_RISK',
           c_alert_normal     TYPE char20 VALUE 'NORMAL',
           c_severity_crit    TYPE char10 VALUE 'CRITICAL',
           c_severity_warn    TYPE char10 VALUE 'WARNING',
           c_severity_norm    TYPE char10 VALUE 'NORMAL'.

DATA: gv_title_inventory  TYPE c LENGTH 30 VALUE 'Inventory Selection',
      gv_title_thresholds TYPE c LENGTH 30 VALUE 'Threshold Settings'.
DATA: tit_inv TYPE c LENGTH 70,
      tit_thr TYPE c LENGTH 70.

TYPES ty_r_matnr TYPE RANGE OF mara-matnr.
TYPES ty_r_werks TYPE RANGE OF marc-werks.
TYPES ty_r_lgort TYPE RANGE OF mard-lgort.

TYPES: BEGIN OF ty_stock_db,
         matnr TYPE mara-matnr,
         maktx TYPE makt-maktx,
         mtart TYPE mara-mtart,
         matkl TYPE mara-matkl,
         werks TYPE marc-werks,
         lgort TYPE mard-lgort,
         meins TYPE mara-meins,
         labst TYPE mard-labst,
       END OF ty_stock_db.

TYPES tt_stock_db TYPE STANDARD TABLE OF ty_stock_db WITH DEFAULT KEY.

TYPES: BEGIN OF ty_move_db,
         matnr      TYPE mseg-matnr,
         werks      TYPE mseg-werks,
         lgort      TYPE mseg-lgort,
         last_budat TYPE mkpf-budat,
       END OF ty_move_db.

TYPES tt_move_db TYPE SORTED TABLE OF ty_move_db
                  WITH UNIQUE KEY matnr werks lgort.

TYPES: BEGIN OF ty_output,
         status_icon         TYPE icon_d,
         alert_priority      TYPE i,
         severity            TYPE char10,
         alert_type          TYPE char20,
         recommendation      TYPE char40,
         matnr               TYPE mara-matnr,
         maktx               TYPE makt-maktx,
         mtart               TYPE mara-mtart,
         matkl               TYPE mara-matkl,
         werks               TYPE marc-werks,
         lgort               TYPE mard-lgort,
         meins               TYPE mara-meins,
         labst               TYPE mard-labst,
         min_threshold       TYPE mard-labst,
         max_threshold       TYPE mard-labst,
         last_movement_date  TYPE mkpf-budat,
         days_since_movement TYPE i,
       END OF ty_output.

TYPES tt_output TYPE STANDARD TABLE OF ty_output WITH DEFAULT KEY.

SELECTION-SCREEN BEGIN OF BLOCK blk1 WITH FRAME TITLE tit_inv.
SELECT-OPTIONS: s_matnr FOR mara-matnr,
                s_werks FOR marc-werks OBLIGATORY,
                s_lgort FOR mard-lgort.
PARAMETERS: p_langu TYPE sylangu DEFAULT sy-langu.
SELECTION-SCREEN END OF BLOCK blk1.

SELECTION-SCREEN BEGIN OF BLOCK blk2 WITH FRAME TITLE tit_thr.
PARAMETERS: p_min  TYPE mard-labst DEFAULT '10' OBLIGATORY,
            p_max  TYPE mard-labst DEFAULT '500' OBLIGATORY,
            p_days TYPE i DEFAULT 90.
SELECTION-SCREEN END OF BLOCK blk2.

INITIALIZATION.
  tit_inv = gv_title_inventory.
  tit_thr = gv_title_thresholds.

CLASS lcl_repository DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS get_stock_data
      IMPORTING
        it_matnr TYPE ty_r_matnr
        it_werks TYPE ty_r_werks
        it_lgort TYPE ty_r_lgort
        iv_langu TYPE sylangu
      RETURNING
        VALUE(rt_stock) TYPE tt_stock_db.

    METHODS get_last_movement
      IMPORTING
        it_matnr TYPE ty_r_matnr
        it_werks TYPE ty_r_werks
        it_lgort TYPE ty_r_lgort
      RETURNING
        VALUE(rt_move) TYPE tt_move_db.
ENDCLASS.

CLASS lcl_alert_service DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS build_alerts
      IMPORTING
        it_stock    TYPE tt_stock_db
        it_move     TYPE tt_move_db
        iv_min      TYPE mard-labst
        iv_max      TYPE mard-labst
        iv_days     TYPE i
        iv_key_date TYPE sy-datum DEFAULT sy-datum
      RETURNING
        VALUE(rt_output) TYPE tt_output.

  PRIVATE SECTION.
    METHODS apply_alert
      IMPORTING
        iv_alert_type TYPE char20
      CHANGING
        cs_output     TYPE ty_output.
ENDCLASS.

CLASS lcl_alv_view DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS display
      IMPORTING
        it_output TYPE tt_output.
ENDCLASS.

CLASS lcl_application DEFINITION FINAL.
  PUBLIC SECTION.
    METHODS run.
ENDCLASS.

AT SELECTION-SCREEN.
  IF p_min > p_max.
    MESSAGE 'Minimum threshold cannot be greater than maximum threshold.' TYPE 'E'.
  ENDIF.

START-OF-SELECTION.
  DATA lo_app TYPE REF TO lcl_application.

  CREATE OBJECT lo_app.
  lo_app->run( ).

CLASS lcl_repository IMPLEMENTATION.
  METHOD get_stock_data.
    SELECT mara~matnr,
           makt~maktx,
           mara~mtart,
           mara~matkl,
           marc~werks,
           mard~lgort,
           mara~meins,
           mard~labst
      FROM mara
      INNER JOIN marc
        ON marc~matnr = mara~matnr
      INNER JOIN mard
        ON mard~matnr = marc~matnr
       AND mard~werks = marc~werks
      LEFT OUTER JOIN makt
        ON makt~matnr = mara~matnr
       AND makt~spras = @iv_langu
      INTO TABLE @rt_stock
      WHERE mara~matnr IN @it_matnr
        AND marc~werks IN @it_werks
        AND mard~lgort IN @it_lgort.

    SORT rt_stock BY werks lgort matnr.
  ENDMETHOD.

  METHOD get_last_movement.
    DATA lt_move TYPE STANDARD TABLE OF ty_move_db WITH DEFAULT KEY.

    SELECT mseg~matnr,
           mseg~werks,
           mseg~lgort,
           MAX( mkpf~budat ) AS last_budat
      FROM mseg
      INNER JOIN mkpf
        ON mkpf~mblnr = mseg~mblnr
       AND mkpf~mjahr = mseg~mjahr
      INTO TABLE @lt_move
      WHERE mseg~matnr IN @it_matnr
        AND mseg~werks IN @it_werks
        AND mseg~lgort IN @it_lgort
      GROUP BY mseg~matnr,
               mseg~werks,
               mseg~lgort.

    rt_move = lt_move.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_alert_service IMPLEMENTATION.
  METHOD build_alerts.
    DATA ls_stock  TYPE ty_stock_db.
    DATA ls_move   TYPE ty_move_db.
    DATA ls_output TYPE ty_output.
    DATA lv_cutoff TYPE sy-datum.

    lv_cutoff = iv_key_date - iv_days.

    LOOP AT it_stock INTO ls_stock.
      CLEAR: ls_move, ls_output.

      ls_output-matnr         = ls_stock-matnr.
      ls_output-maktx         = ls_stock-maktx.
      ls_output-mtart         = ls_stock-mtart.
      ls_output-matkl         = ls_stock-matkl.
      ls_output-werks         = ls_stock-werks.
      ls_output-lgort         = ls_stock-lgort.
      ls_output-meins         = ls_stock-meins.
      ls_output-labst         = ls_stock-labst.
      ls_output-min_threshold = iv_min.
      ls_output-max_threshold = iv_max.

      READ TABLE it_move INTO ls_move
        WITH TABLE KEY matnr = ls_stock-matnr
                       werks = ls_stock-werks
                       lgort = ls_stock-lgort.
      IF sy-subrc = 0.
        ls_output-last_movement_date  = ls_move-last_budat.
        ls_output-days_since_movement = iv_key_date - ls_move-last_budat.
      ENDIF.

      IF ls_stock-labst < iv_min.
        apply_alert(
          EXPORTING
            iv_alert_type = c_alert_understock
          CHANGING
            cs_output     = ls_output ).
      ELSEIF ls_stock-labst > iv_max.
        apply_alert(
          EXPORTING
            iv_alert_type = c_alert_overstock
          CHANGING
            cs_output     = ls_output ).
      ELSEIF iv_days > 0
         AND ls_stock-labst > 0
         AND ( ls_output-last_movement_date IS INITIAL
            OR ls_output-last_movement_date <= lv_cutoff ).
        apply_alert(
          EXPORTING
            iv_alert_type = c_alert_nomove
          CHANGING
            cs_output     = ls_output ).
      ELSE.
        apply_alert(
          EXPORTING
            iv_alert_type = c_alert_normal
          CHANGING
            cs_output     = ls_output ).
      ENDIF.

      APPEND ls_output TO rt_output.
    ENDLOOP.

    SORT rt_output BY alert_priority
                      werks
                      lgort
                      matnr.
  ENDMETHOD.

  METHOD apply_alert.
    CASE iv_alert_type.
      WHEN c_alert_understock.
        cs_output-alert_priority  = 1.
        cs_output-alert_type     = c_alert_understock.
        cs_output-severity       = c_severity_crit.
        cs_output-recommendation = 'Reorder or replenish stock'.
        cs_output-status_icon    = icon_red_light.

      WHEN c_alert_overstock.
        cs_output-alert_priority  = 2.
        cs_output-alert_type     = c_alert_overstock.
        cs_output-severity       = c_severity_warn.
        cs_output-recommendation = 'Review excess inventory'.
        cs_output-status_icon    = icon_yellow_light.

      WHEN c_alert_nomove.
        cs_output-alert_priority  = 2.
        cs_output-alert_type     = c_alert_nomove.
        cs_output-severity       = c_severity_warn.
        cs_output-recommendation = 'Review non-moving stock'.
        cs_output-status_icon    = icon_yellow_light.

      WHEN OTHERS.
        cs_output-alert_priority  = 3.
        cs_output-alert_type     = c_alert_normal.
        cs_output-severity       = c_severity_norm.
        cs_output-recommendation = 'Stock within threshold'.
        cs_output-status_icon    = icon_green_light.
    ENDCASE.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_alv_view IMPLEMENTATION.
  METHOD display.
    DATA lt_output TYPE tt_output.
    DATA lo_alv    TYPE REF TO cl_salv_table.
    DATA lo_cols   TYPE REF TO cl_salv_columns_table.
    DATA lo_col    TYPE REF TO cl_salv_column_table.

    lt_output = it_output.

    TRY.
        cl_salv_table=>factory(
          IMPORTING
            r_salv_table = lo_alv
          CHANGING
            t_table      = lt_output ).

        lo_alv->get_functions( )->set_all( abap_true ).
        lo_alv->get_columns( )->set_optimize( abap_true ).
        lo_alv->get_display_settings( )->set_striped_pattern( abap_true ).
        lo_alv->get_display_settings( )->set_list_header(
          'Exception-Based Inventory Alert System' ).

        lo_cols = lo_alv->get_columns( ).

        TRY.
            lo_col ?= lo_cols->get_column( 'STATUS_ICON' ).
            lo_col->set_icon( abap_true ).
            lo_col->set_short_text( 'Sts' ).
            lo_col->set_medium_text( 'Status' ).
            lo_col->set_long_text( 'Status Icon' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'ALERT_PRIORITY' ).
            lo_col->set_technical( abap_true ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'ALERT_TYPE' ).
            lo_col->set_long_text( 'Alert Type' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'RECOMMENDATION' ).
            lo_col->set_long_text( 'Recommended Action' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'LABST' ).
            lo_col->set_long_text( 'Unrestricted Stock' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'LAST_MOVEMENT_DATE' ).
            lo_col->set_long_text( 'Last Movement Date' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        TRY.
            lo_col ?= lo_cols->get_column( 'DAYS_SINCE_MOVEMENT' ).
            lo_col->set_long_text( 'Days Since Movement' ).
          CATCH cx_salv_not_found.
        ENDTRY.

        lo_alv->display( ).
      CATCH cx_salv_msg INTO DATA(lx_salv).
        MESSAGE lx_salv->get_text( ) TYPE 'I' DISPLAY LIKE 'E'.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.

CLASS lcl_application IMPLEMENTATION.
  METHOD run.
    DATA lo_repo    TYPE REF TO lcl_repository.
    DATA lo_service TYPE REF TO lcl_alert_service.
    DATA lo_view    TYPE REF TO lcl_alv_view.
    DATA lt_stock   TYPE tt_stock_db.
    DATA lt_move    TYPE tt_move_db.
    DATA lt_output  TYPE tt_output.

    CREATE OBJECT lo_repo.
    CREATE OBJECT lo_service.
    CREATE OBJECT lo_view.

    lt_stock = lo_repo->get_stock_data(
      it_matnr = s_matnr[]
      it_werks = s_werks[]
      it_lgort = s_lgort[]
      iv_langu = p_langu ).

    IF lt_stock IS INITIAL.
      MESSAGE 'No inventory records found for the entered selection.' TYPE 'I'.
      RETURN.
    ENDIF.

    IF p_days > 0.
      lt_move = lo_repo->get_last_movement(
        it_matnr = s_matnr[]
        it_werks = s_werks[]
        it_lgort = s_lgort[] ).
    ENDIF.

    lt_output = lo_service->build_alerts(
      it_stock = lt_stock
      it_move  = lt_move
      iv_min   = p_min
      iv_max   = p_max
      iv_days  = p_days ).

    lo_view->display( lt_output ).
  ENDMETHOD.
ENDCLASS.

CLASS ltc_alert_service DEFINITION FINAL
  FOR TESTING
  DURATION SHORT
  RISK LEVEL HARMLESS.

  PRIVATE SECTION.
    DATA mo_service TYPE REF TO lcl_alert_service.

    METHODS setup.
    METHODS build_stock
      IMPORTING
        iv_qty TYPE mard-labst
      RETURNING
        VALUE(rs_stock) TYPE ty_stock_db.
    METHODS build_move
      IMPORTING
        iv_date TYPE mkpf-budat
      RETURNING
        VALUE(rs_move) TYPE ty_move_db.
    METHODS should_mark_understock FOR TESTING.
    METHODS should_mark_overstock FOR TESTING.
    METHODS should_mark_no_movement FOR TESTING.
    METHODS should_mark_normal FOR TESTING.
ENDCLASS.

CLASS ltc_alert_service IMPLEMENTATION.
  METHOD setup.
    CREATE OBJECT mo_service.
  ENDMETHOD.

  METHOD build_stock.
    rs_stock-matnr = 'MAT1001'.
    rs_stock-maktx = 'Demo Material'.
    rs_stock-mtart = 'ROH'.
    rs_stock-matkl = 'TEST'.
    rs_stock-werks = '1000'.
    rs_stock-lgort = '0001'.
    rs_stock-meins = 'EA'.
    rs_stock-labst = iv_qty.
  ENDMETHOD.

  METHOD build_move.
    rs_move-matnr      = 'MAT1001'.
    rs_move-werks      = '1000'.
    rs_move-lgort      = '0001'.
    rs_move-last_budat = iv_date.
  ENDMETHOD.

  METHOD should_mark_understock.
    DATA ls_stock  TYPE ty_stock_db.
    DATA lt_stock  TYPE tt_stock_db.
    DATA lt_move   TYPE tt_move_db.
    DATA lt_output TYPE tt_output.
    DATA ls_output TYPE ty_output.

    ls_stock = build_stock( iv_qty = '5' ).
    APPEND ls_stock TO lt_stock.

    lt_output = mo_service->build_alerts(
      it_stock    = lt_stock
      it_move     = lt_move
      iv_min      = '10'
      iv_max      = '500'
      iv_days     = 90
      iv_key_date = '20260421' ).

    READ TABLE lt_output INTO ls_output INDEX 1.

    cl_abap_unit_assert=>assert_equals(
      act = ls_output-alert_type
      exp = c_alert_understock ).
  ENDMETHOD.

  METHOD should_mark_overstock.
    DATA ls_stock  TYPE ty_stock_db.
    DATA lt_stock  TYPE tt_stock_db.
    DATA lt_move   TYPE tt_move_db.
    DATA lt_output TYPE tt_output.
    DATA ls_output TYPE ty_output.

    ls_stock = build_stock( iv_qty = '750' ).
    APPEND ls_stock TO lt_stock.

    lt_output = mo_service->build_alerts(
      it_stock    = lt_stock
      it_move     = lt_move
      iv_min      = '10'
      iv_max      = '500'
      iv_days     = 90
      iv_key_date = '20260421' ).

    READ TABLE lt_output INTO ls_output INDEX 1.

    cl_abap_unit_assert=>assert_equals(
      act = ls_output-alert_type
      exp = c_alert_overstock ).
  ENDMETHOD.

  METHOD should_mark_no_movement.
    DATA ls_stock  TYPE ty_stock_db.
    DATA ls_move   TYPE ty_move_db.
    DATA lt_stock  TYPE tt_stock_db.
    DATA lt_move   TYPE tt_move_db.
    DATA lt_output TYPE tt_output.
    DATA ls_output TYPE ty_output.

    ls_stock = build_stock( iv_qty = '120' ).
    APPEND ls_stock TO lt_stock.

    ls_move = build_move( iv_date = '20251201' ).
    INSERT ls_move INTO TABLE lt_move.

    lt_output = mo_service->build_alerts(
      it_stock    = lt_stock
      it_move     = lt_move
      iv_min      = '10'
      iv_max      = '500'
      iv_days     = 90
      iv_key_date = '20260421' ).

    READ TABLE lt_output INTO ls_output INDEX 1.

    cl_abap_unit_assert=>assert_equals(
      act = ls_output-alert_type
      exp = c_alert_nomove ).
  ENDMETHOD.

  METHOD should_mark_normal.
    DATA ls_stock  TYPE ty_stock_db.
    DATA ls_move   TYPE ty_move_db.
    DATA lt_stock  TYPE tt_stock_db.
    DATA lt_move   TYPE tt_move_db.
    DATA lt_output TYPE tt_output.
    DATA ls_output TYPE ty_output.

    ls_stock = build_stock( iv_qty = '80' ).
    APPEND ls_stock TO lt_stock.

    ls_move = build_move( iv_date = '20260410' ).
    INSERT ls_move INTO TABLE lt_move.

    lt_output = mo_service->build_alerts(
      it_stock    = lt_stock
      it_move     = lt_move
      iv_min      = '10'
      iv_max      = '500'
      iv_days     = 90
      iv_key_date = '20260421' ).

    READ TABLE lt_output INTO ls_output INDEX 1.

    cl_abap_unit_assert=>assert_equals(
      act = ls_output-alert_type
      exp = c_alert_normal ).
  ENDMETHOD.
ENDCLASS.
