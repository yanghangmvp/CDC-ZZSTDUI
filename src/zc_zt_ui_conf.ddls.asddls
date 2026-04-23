@Metadata.allowExtensions: true
@Metadata.ignorePropagatedAnnotations: true
@EndUserText: {
  label: '###GENERATED Core Data Service Entity'
}
@ObjectModel: {
  sapObjectNodeType.name: 'ZT_UI_CONF'
}
@AccessControl.authorizationCheck: #NOT_REQUIRED
define root view entity ZC_ZT_UI_CONF
  provider contract transactional_query
  as projection on ZR_ZT_UI_CONF
  association [1..1] to ZR_ZT_UI_CONF as _BaseEntity on $projection.Code = _BaseEntity.Code
{
  key Code,
  Fname,
  Mname,
  Description,
  @Semantics: {
    user.createdBy: true
  }
  CreatedBy,
  @Semantics: {
    systemDateTime.createdAt: true
  }
  CreatedAt,
  @Semantics: {
    user.lastChangedBy: true
  }
  LastChangedBy,
  @Semantics: {
    systemDateTime.lastChangedAt: true
  }
  LastChangedAt,
  @Semantics: {
    systemDateTime.localInstanceLastChangedAt: true
  }
  LocalLastChangedAt,
  _BaseEntity
}
