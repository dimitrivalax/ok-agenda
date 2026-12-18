// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cache_dao.dart';

// ignore_for_file: type=lint
mixin _$CacheDaoMixin on DatabaseAccessor<AppDatabase> {
  $HolidayCacheTable get holidayCache => attachedDatabase.holidayCache;
  $WeatherCacheTable get weatherCache => attachedDatabase.weatherCache;
  CacheDaoManager get managers => CacheDaoManager(this);
}

class CacheDaoManager {
  final _$CacheDaoMixin _db;
  CacheDaoManager(this._db);
  $$HolidayCacheTableTableManager get holidayCache =>
      $$HolidayCacheTableTableManager(_db.attachedDatabase, _db.holidayCache);
  $$WeatherCacheTableTableManager get weatherCache =>
      $$WeatherCacheTableTableManager(_db.attachedDatabase, _db.weatherCache);
}
