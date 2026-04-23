CLASS zzcl_ui_mm001 DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    TYPES: BEGIN OF ty_puritem,
             purchaseorderitem         TYPE ebelp,
             material                  TYPE matnr,
             purchaseorderitemtext     TYPE c LENGTH 40,
             orderquantity             TYPE menge_d,
             purchaseorderquantityunit TYPE meins,
             werks                     TYPE werks_d,
           END OF ty_puritem,
           tty_puritem TYPE TABLE OF ty_puritem WITH EMPTY KEY.
    TYPES: BEGIN OF ty_purhead,
             purchaseorder TYPE ebeln,
             supplier      TYPE lifnr,
             suppliername  TYPE c LENGTH 20,
           END OF ty_purhead.

    TYPES: BEGIN OF ty_data,
             docno   TYPE string,
             purno   TYPE string,
             purhead TYPE ty_purhead,
             puritem TYPE tty_puritem,
           END OF ty_data.

    DATA gs_data TYPE ty_data.

    " 查询数据
    METHODS migo
      IMPORTING reqparam TYPE string
      EXPORTING restype  TYPE string
                resmsg   TYPE string
                resdata  TYPE string.

    " 打印
    METHODS print
      IMPORTING reqparam TYPE string
      EXPORTING restype  TYPE string
                resmsg   TYPE string
                resdata  TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZZCL_UI_MM001 IMPLEMENTATION.


  METHOD migo.
    DATA:lv_ebeln TYPE i_purchaseorderapi01-purchaseorder.
    "JSON转内表
    /ui2/cl_json=>deserialize( EXPORTING json = reqparam CHANGING data = gs_data ).

    lv_ebeln = gs_data-purno.
    lv_ebeln = |{ lv_ebeln ALPHA = IN }|.


    SELECT SINGLE
           a~purchaseorder,
           a~supplier,
           \_supplier-suppliername
      FROM i_purchaseorderapi01 AS a
     WHERE a~purchaseorder = @lv_ebeln
      INTO @DATA(ls_ekko).

    SELECT a~purchaseorder,
           a~purchaseorderitem,
           a~material,
           a~purchaseorderitemtext,
           a~orderquantity,
           f~unitofmeasurecommercialname AS purchaseorderquantityunit
      FROM i_purchaseorderitemapi01 AS a
      LEFT JOIN i_unitofmeasurecommercialname WITH PRIVILEGED ACCESS AS f
                  ON f~unitofmeasure = a~purchaseorderquantityunit AND f~language = @sy-langu
     WHERE a~purchaseorder = @lv_ebeln
      INTO TABLE @DATA(lt_ekpo).

    gs_data-purhead-purchaseorder = ls_ekko-purchaseorder.
    gs_data-purhead-supplier = ls_ekko-supplier.
    gs_data-purhead-suppliername = ls_ekko-suppliername.

    CLEAR:gs_data-puritem.
    LOOP AT lt_ekpo INTO DATA(ls_ekpo).

      APPEND VALUE #( purchaseorderitem = ls_ekpo-purchaseorderitem
                      material = ls_ekpo-material
                      purchaseorderitemtext = ls_ekpo-purchaseorderitemtext
                      orderquantity = ls_ekpo-orderquantity
                      purchaseorderquantityunit = ls_ekpo-purchaseorderquantityunit


                     ) TO gs_data-puritem.
    ENDLOOP.

    resdata = /ui2/cl_json=>serialize( data  = gs_data pretty_name = 'L' ).
    restype = 'S'.
    resmsg = '查询成功'.
  ENDMETHOD.


  METHOD print.
    "JSON转内表
    /ui2/cl_json=>deserialize( EXPORTING json = reqparam CHANGING data = gs_data ).

    DATA:lt_param TYPE TABLE FOR ACTION IMPORT zr_zt_print_log~createprintrecord.
    APPEND INITIAL LINE TO lt_param ASSIGNING FIELD-SYMBOL(<fs_param>).
    <fs_param>-%param-sendtoprintqueue = abap_true.
    <fs_param>-%param-numberofcopies = 1.
    <fs_param>-%param-providedkeys = ' { "MATNR":"12344" }  '.
    <fs_param>-%param-printqueue = 'TEST_17270'.
    <fs_param>-%param-templatename = '17270_test002'.


    MODIFY ENTITY zr_zt_print_log
    EXECUTE createprintrecord
      FROM lt_param
    FAILED DATA(failed)
   REPORTED DATA(reported)
    .

    resdata = /ui2/cl_json=>serialize( data  = gs_data pretty_name = 'L' ).
    restype = 'S'.
    resmsg = '打印成功'.
  ENDMETHOD.
ENDCLASS.
