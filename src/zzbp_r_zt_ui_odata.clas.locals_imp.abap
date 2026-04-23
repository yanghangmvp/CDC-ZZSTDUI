CLASS lhc_zr_zt_ui_odata DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.

    METHODS get_instance_authorizations FOR INSTANCE AUTHORIZATION
      IMPORTING keys REQUEST requested_authorizations FOR zr_zt_ui_odata RESULT result.

    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR zr_zt_ui_odata RESULT result.

    METHODS process FOR DETERMINE ON MODIFY
      IMPORTING keys FOR zr_zt_ui_odata~process.

ENDCLASS.

CLASS lhc_zr_zt_ui_odata IMPLEMENTATION.

  METHOD get_instance_authorizations.
  ENDMETHOD.

  METHOD get_global_authorizations.
  ENDMETHOD.

  METHOD process.    "Read travel instances of the transferred keys
    READ ENTITIES OF zr_zt_ui_odata IN LOCAL MODE
  ENTITY odata
     ALL FIELDS
    WITH CORRESPONDING #( keys )
  RESULT DATA(lt_odata)
  FAILED DATA(read_failed).

    "If overall travel status is already set, do nothing, i.e. remove such instances
    CHECK lt_odata[] IS NOT INITIAL.

    READ TABLE lt_odata INTO DATA(ls_odata) INDEX 1.
    IF sy-subrc = 0.
      "获取配置表数据
      SELECT SINGLE *
        FROM zzt_ui_conf
       WHERE code = @ls_odata-code
        INTO @DATA(ls_conf).
      IF sy-subrc = 0.
        TRY.
            TRANSLATE ls_conf-fname TO UPPER CASE.
            TRANSLATE ls_conf-mname TO UPPER CASE.
            DATA: lo_object TYPE REF TO object.
            CREATE OBJECT lo_object TYPE (ls_conf-fname).
            CALL METHOD lo_object->(ls_conf-mname)
              EXPORTING
                reqparam = ls_odata-reqparam
              IMPORTING
                restype  = ls_odata-restype
                resmsg   = ls_odata-resmsg
                resdata  = ls_odata-resdata.
          CATCH cx_root INTO DATA(lr_root).
            ls_odata-restype = 'E'.
            ls_odata-resmsg = lr_root->get_longtext( ).
        ENDTRY.
      ELSE.
        ls_odata-restype = 'E'.
        ls_odata-resmsg = '方法未配置'.
      ENDIF.


      MODIFY ENTITIES OF zr_zt_ui_odata IN LOCAL MODE
        ENTITY odata
          UPDATE SET FIELDS
          WITH VALUE #( ( %tky    = ls_odata-%tky
                          restype = ls_odata-restype
                          resdata = ls_odata-resdata
                          resmsg = ls_odata-resmsg ) )
      REPORTED DATA(update_reported)
      FAILED DATA(update_failed)
      MAPPED DATA(update_mapped).

      "Set the changing parameter
      reported = CORRESPONDING #( DEEP update_reported ).

    ENDIF.
  ENDMETHOD.

ENDCLASS.
