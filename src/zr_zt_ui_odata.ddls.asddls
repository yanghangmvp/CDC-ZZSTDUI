@AccessControl.authorizationCheck: #NOT_REQUIRED
@Metadata.allowExtensions: true
@EndUserText.label: '###GENERATED Core Data Service Entity'
define root view entity ZR_ZT_UI_ODATA

  as select from zzt_ui_odata as odata
{
  key uuid       as uuid,
      zzcode     as code,
      zzreqparam as reqparam,
      zzrestype  as restype,
      zzresmsg   as resmsg,
      zzresdata  as resdata

}
