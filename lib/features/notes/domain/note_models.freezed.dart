// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'note_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$NoteFolder {

 String get id; String get name; int get colorHex; int get sortOrder;
/// Create a copy of NoteFolder
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteFolderCopyWith<NoteFolder> get copyWith => _$NoteFolderCopyWithImpl<NoteFolder>(this as NoteFolder, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteFolder;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteFolder&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.colorHex, _this.colorHex) || other.colorHex == _this.colorHex)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}


@override
int get hashCode {
  final _this = this as NoteFolder;
  return Object.hash(runtimeType,_this.id,_this.name,_this.colorHex,_this.sortOrder);
}

@override
String toString() {
  final _this = this as NoteFolder;
  return 'NoteFolder(id: ${_this.id}, name: ${_this.name}, colorHex: ${_this.colorHex}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $NoteFolderCopyWith<$Res>  {
  factory $NoteFolderCopyWith(NoteFolder value, $Res Function(NoteFolder) _then) = _$NoteFolderCopyWithImpl;
@useResult
$Res call({
 String id, String name, int colorHex, int sortOrder
});




}
/// @nodoc
class _$NoteFolderCopyWithImpl<$Res>
    implements $NoteFolderCopyWith<$Res> {
  _$NoteFolderCopyWithImpl(this._self, this._then);

  final NoteFolder _self;
  final $Res Function(NoteFolder) _then;

/// Create a copy of NoteFolder
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? sortOrder = null,}) {
  return _then(NoteFolder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteFolder].
extension NoteFolderPatterns on NoteFolder {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteFolder value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteFolder() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteFolder value)  $default,){
final _that = this;
switch (_that) {
case _NoteFolder():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteFolder value)?  $default,){
final _that = this;
switch (_that) {
case _NoteFolder() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteFolder() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.sortOrder);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _NoteFolder():
return $default(_that.id,_that.name,_that.colorHex,_that.sortOrder);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int colorHex,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _NoteFolder() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _NoteFolder implements NoteFolder {
  const _NoteFolder({required this.id, required this.name, required this.colorHex, this.sortOrder = 0});
  

@override final  String id;
@override final  String name;
@override final  int colorHex;
@override@JsonKey() final  int sortOrder;

/// Create a copy of NoteFolder
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteFolderCopyWith<_NoteFolder> get copyWith => __$NoteFolderCopyWithImpl<_NoteFolder>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteFolder&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,colorHex,sortOrder);
}

@override
String toString() {
    return 'NoteFolder(id: $id, name: $name, colorHex: $colorHex, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$NoteFolderCopyWith<$Res> implements $NoteFolderCopyWith<$Res> {
  factory _$NoteFolderCopyWith(_NoteFolder value, $Res Function(_NoteFolder) _then) = __$NoteFolderCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int colorHex, int sortOrder
});




}
/// @nodoc
class __$NoteFolderCopyWithImpl<$Res>
    implements _$NoteFolderCopyWith<$Res> {
  __$NoteFolderCopyWithImpl(this._self, this._then);

  final _NoteFolder _self;
  final $Res Function(_NoteFolder) _then;

/// Create a copy of NoteFolder
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? sortOrder = null,}) {
  return _then(_NoteFolder(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$NoteTag {

 String get id; String get name; int get colorHex;
/// Create a copy of NoteTag
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteTagCopyWith<NoteTag> get copyWith => _$NoteTagCopyWithImpl<NoteTag>(this as NoteTag, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteTag;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteTag&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.colorHex, _this.colorHex) || other.colorHex == _this.colorHex));
}


@override
int get hashCode {
  final _this = this as NoteTag;
  return Object.hash(runtimeType,_this.id,_this.name,_this.colorHex);
}

@override
String toString() {
  final _this = this as NoteTag;
  return 'NoteTag(id: ${_this.id}, name: ${_this.name}, colorHex: ${_this.colorHex})';
}


}

/// @nodoc
abstract mixin class $NoteTagCopyWith<$Res>  {
  factory $NoteTagCopyWith(NoteTag value, $Res Function(NoteTag) _then) = _$NoteTagCopyWithImpl;
@useResult
$Res call({
 String id, String name, int colorHex
});




}
/// @nodoc
class _$NoteTagCopyWithImpl<$Res>
    implements $NoteTagCopyWith<$Res> {
  _$NoteTagCopyWithImpl(this._self, this._then);

  final NoteTag _self;
  final $Res Function(NoteTag) _then;

/// Create a copy of NoteTag
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? colorHex = null,}) {
  return _then(NoteTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteTag].
extension NoteTagPatterns on NoteTag {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteTag value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteTag() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteTag value)  $default,){
final _that = this;
switch (_that) {
case _NoteTag():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteTag value)?  $default,){
final _that = this;
switch (_that) {
case _NoteTag() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteTag() when $default != null:
return $default(_that.id,_that.name,_that.colorHex);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex)  $default,) {final _that = this;
switch (_that) {
case _NoteTag():
return $default(_that.id,_that.name,_that.colorHex);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int colorHex)?  $default,) {final _that = this;
switch (_that) {
case _NoteTag() when $default != null:
return $default(_that.id,_that.name,_that.colorHex);case _:
  return null;

}
}

}

/// @nodoc


class _NoteTag implements NoteTag {
  const _NoteTag({required this.id, required this.name, required this.colorHex});
  

@override final  String id;
@override final  String name;
@override final  int colorHex;

/// Create a copy of NoteTag
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteTagCopyWith<_NoteTag> get copyWith => __$NoteTagCopyWithImpl<_NoteTag>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteTag&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,colorHex);
}

@override
String toString() {
    return 'NoteTag(id: $id, name: $name, colorHex: $colorHex)';
}


}

/// @nodoc
abstract mixin class _$NoteTagCopyWith<$Res> implements $NoteTagCopyWith<$Res> {
  factory _$NoteTagCopyWith(_NoteTag value, $Res Function(_NoteTag) _then) = __$NoteTagCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int colorHex
});




}
/// @nodoc
class __$NoteTagCopyWithImpl<$Res>
    implements _$NoteTagCopyWith<$Res> {
  __$NoteTagCopyWithImpl(this._self, this._then);

  final _NoteTag _self;
  final $Res Function(_NoteTag) _then;

/// Create a copy of NoteTag
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? colorHex = null,}) {
  return _then(_NoteTag(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$NoteAttachment {

 String get id; String get noteId; String get filePath; String get mimeType; int get sortOrder; DateTime get createdAt;
/// Create a copy of NoteAttachment
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteAttachmentCopyWith<NoteAttachment> get copyWith => _$NoteAttachmentCopyWithImpl<NoteAttachment>(this as NoteAttachment, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteAttachment;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteAttachment&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.noteId, _this.noteId) || other.noteId == _this.noteId)&&(identical(other.filePath, _this.filePath) || other.filePath == _this.filePath)&&(identical(other.mimeType, _this.mimeType) || other.mimeType == _this.mimeType)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as NoteAttachment;
  return Object.hash(runtimeType,_this.id,_this.noteId,_this.filePath,_this.mimeType,_this.sortOrder,_this.createdAt);
}

@override
String toString() {
  final _this = this as NoteAttachment;
  return 'NoteAttachment(id: ${_this.id}, noteId: ${_this.noteId}, filePath: ${_this.filePath}, mimeType: ${_this.mimeType}, sortOrder: ${_this.sortOrder}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $NoteAttachmentCopyWith<$Res>  {
  factory $NoteAttachmentCopyWith(NoteAttachment value, $Res Function(NoteAttachment) _then) = _$NoteAttachmentCopyWithImpl;
@useResult
$Res call({
 String id, String noteId, String filePath, String mimeType, int sortOrder, DateTime createdAt
});




}
/// @nodoc
class _$NoteAttachmentCopyWithImpl<$Res>
    implements $NoteAttachmentCopyWith<$Res> {
  _$NoteAttachmentCopyWithImpl(this._self, this._then);

  final NoteAttachment _self;
  final $Res Function(NoteAttachment) _then;

/// Create a copy of NoteAttachment
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? noteId = null,Object? filePath = null,Object? mimeType = null,Object? sortOrder = null,Object? createdAt = null,}) {
  return _then(NoteAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteAttachment].
extension NoteAttachmentPatterns on NoteAttachment {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteAttachment value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteAttachment() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteAttachment value)  $default,){
final _that = this;
switch (_that) {
case _NoteAttachment():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteAttachment value)?  $default,){
final _that = this;
switch (_that) {
case _NoteAttachment() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String noteId,  String filePath,  String mimeType,  int sortOrder,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteAttachment() when $default != null:
return $default(_that.id,_that.noteId,_that.filePath,_that.mimeType,_that.sortOrder,_that.createdAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String noteId,  String filePath,  String mimeType,  int sortOrder,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _NoteAttachment():
return $default(_that.id,_that.noteId,_that.filePath,_that.mimeType,_that.sortOrder,_that.createdAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String noteId,  String filePath,  String mimeType,  int sortOrder,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _NoteAttachment() when $default != null:
return $default(_that.id,_that.noteId,_that.filePath,_that.mimeType,_that.sortOrder,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _NoteAttachment implements NoteAttachment {
  const _NoteAttachment({required this.id, required this.noteId, required this.filePath, required this.mimeType, this.sortOrder = 0, required this.createdAt});
  

@override final  String id;
@override final  String noteId;
@override final  String filePath;
@override final  String mimeType;
@override@JsonKey() final  int sortOrder;
@override final  DateTime createdAt;

/// Create a copy of NoteAttachment
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteAttachmentCopyWith<_NoteAttachment> get copyWith => __$NoteAttachmentCopyWithImpl<_NoteAttachment>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteAttachment&&(identical(other.id, id) || other.id == id)&&(identical(other.noteId, noteId) || other.noteId == noteId)&&(identical(other.filePath, filePath) || other.filePath == filePath)&&(identical(other.mimeType, mimeType) || other.mimeType == mimeType)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,noteId,filePath,mimeType,sortOrder,createdAt);
}

@override
String toString() {
    return 'NoteAttachment(id: $id, noteId: $noteId, filePath: $filePath, mimeType: $mimeType, sortOrder: $sortOrder, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$NoteAttachmentCopyWith<$Res> implements $NoteAttachmentCopyWith<$Res> {
  factory _$NoteAttachmentCopyWith(_NoteAttachment value, $Res Function(_NoteAttachment) _then) = __$NoteAttachmentCopyWithImpl;
@override @useResult
$Res call({
 String id, String noteId, String filePath, String mimeType, int sortOrder, DateTime createdAt
});




}
/// @nodoc
class __$NoteAttachmentCopyWithImpl<$Res>
    implements _$NoteAttachmentCopyWith<$Res> {
  __$NoteAttachmentCopyWithImpl(this._self, this._then);

  final _NoteAttachment _self;
  final $Res Function(_NoteAttachment) _then;

/// Create a copy of NoteAttachment
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? noteId = null,Object? filePath = null,Object? mimeType = null,Object? sortOrder = null,Object? createdAt = null,}) {
  return _then(_NoteAttachment(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,noteId: null == noteId ? _self.noteId : noteId // ignore: cast_nullable_to_non_nullable
as String,filePath: null == filePath ? _self.filePath : filePath // ignore: cast_nullable_to_non_nullable
as String,mimeType: null == mimeType ? _self.mimeType : mimeType // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$NoteItem {

 String get id; String? get folderId; String get title; List<NoteBlock> get blocks; String get plainText; int? get colorHex; bool get isPinned; DateTime? get reminderAt; String? get reminderRrule; bool get showInCalendar; int? get notificationId; String? get linkedEventId; DateTime? get linkedDate; bool get isArchived; DateTime get createdAt; DateTime get updatedAt; List<NoteTag> get tags; List<NoteAttachment> get attachments;
/// Create a copy of NoteItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NoteItemCopyWith<NoteItem> get copyWith => _$NoteItemCopyWithImpl<NoteItem>(this as NoteItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NoteItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NoteItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.folderId, _this.folderId) || other.folderId == _this.folderId)&&(identical(other.title, _this.title) || other.title == _this.title)&&const DeepCollectionEquality().equals(other.blocks, _this.blocks)&&(identical(other.plainText, _this.plainText) || other.plainText == _this.plainText)&&(identical(other.colorHex, _this.colorHex) || other.colorHex == _this.colorHex)&&(identical(other.isPinned, _this.isPinned) || other.isPinned == _this.isPinned)&&(identical(other.reminderAt, _this.reminderAt) || other.reminderAt == _this.reminderAt)&&(identical(other.reminderRrule, _this.reminderRrule) || other.reminderRrule == _this.reminderRrule)&&(identical(other.showInCalendar, _this.showInCalendar) || other.showInCalendar == _this.showInCalendar)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.linkedEventId, _this.linkedEventId) || other.linkedEventId == _this.linkedEventId)&&(identical(other.linkedDate, _this.linkedDate) || other.linkedDate == _this.linkedDate)&&(identical(other.isArchived, _this.isArchived) || other.isArchived == _this.isArchived)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.tags, _this.tags)&&const DeepCollectionEquality().equals(other.attachments, _this.attachments));
}


@override
int get hashCode {
  final _this = this as NoteItem;
  return Object.hash(runtimeType,_this.id,_this.folderId,_this.title,const DeepCollectionEquality().hash(_this.blocks),_this.plainText,_this.colorHex,_this.isPinned,_this.reminderAt,_this.reminderRrule,_this.showInCalendar,_this.notificationId,_this.linkedEventId,_this.linkedDate,_this.isArchived,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.tags),const DeepCollectionEquality().hash(_this.attachments));
}

@override
String toString() {
  final _this = this as NoteItem;
  return 'NoteItem(id: ${_this.id}, folderId: ${_this.folderId}, title: ${_this.title}, blocks: ${_this.blocks}, plainText: ${_this.plainText}, colorHex: ${_this.colorHex}, isPinned: ${_this.isPinned}, reminderAt: ${_this.reminderAt}, reminderRrule: ${_this.reminderRrule}, showInCalendar: ${_this.showInCalendar}, notificationId: ${_this.notificationId}, linkedEventId: ${_this.linkedEventId}, linkedDate: ${_this.linkedDate}, isArchived: ${_this.isArchived}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, tags: ${_this.tags}, attachments: ${_this.attachments})';
}


}

/// @nodoc
abstract mixin class $NoteItemCopyWith<$Res>  {
  factory $NoteItemCopyWith(NoteItem value, $Res Function(NoteItem) _then) = _$NoteItemCopyWithImpl;
@useResult
$Res call({
 String id, String? folderId, String title, List<NoteBlock> blocks, String plainText, int? colorHex, bool isPinned, DateTime? reminderAt, String? reminderRrule, bool showInCalendar, int? notificationId, String? linkedEventId, DateTime? linkedDate, bool isArchived, DateTime createdAt, DateTime updatedAt, List<NoteTag> tags, List<NoteAttachment> attachments
});




}
/// @nodoc
class _$NoteItemCopyWithImpl<$Res>
    implements $NoteItemCopyWith<$Res> {
  _$NoteItemCopyWithImpl(this._self, this._then);

  final NoteItem _self;
  final $Res Function(NoteItem) _then;

/// Create a copy of NoteItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? folderId = freezed,Object? title = null,Object? blocks = null,Object? plainText = null,Object? colorHex = freezed,Object? isPinned = null,Object? reminderAt = freezed,Object? reminderRrule = freezed,Object? showInCalendar = null,Object? notificationId = freezed,Object? linkedEventId = freezed,Object? linkedDate = freezed,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? tags = null,Object? attachments = null,}) {
  return _then(NoteItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,blocks: null == blocks ? _self.blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<NoteBlock>,plainText: null == plainText ? _self.plainText : plainText // ignore: cast_nullable_to_non_nullable
as String,colorHex: freezed == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderRrule: freezed == reminderRrule ? _self.reminderRrule : reminderRrule // ignore: cast_nullable_to_non_nullable
as String?,showInCalendar: null == showInCalendar ? _self.showInCalendar : showInCalendar // ignore: cast_nullable_to_non_nullable
as bool,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int?,linkedEventId: freezed == linkedEventId ? _self.linkedEventId : linkedEventId // ignore: cast_nullable_to_non_nullable
as String?,linkedDate: freezed == linkedDate ? _self.linkedDate : linkedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,tags: null == tags ? _self.tags : tags // ignore: cast_nullable_to_non_nullable
as List<NoteTag>,attachments: null == attachments ? _self.attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<NoteAttachment>,
  ));
}

}


/// Adds pattern-matching-related methods to [NoteItem].
extension NoteItemPatterns on NoteItem {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NoteItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NoteItem() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NoteItem value)  $default,){
final _that = this;
switch (_that) {
case _NoteItem():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NoteItem value)?  $default,){
final _that = this;
switch (_that) {
case _NoteItem() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? folderId,  String title,  List<NoteBlock> blocks,  String plainText,  int? colorHex,  bool isPinned,  DateTime? reminderAt,  String? reminderRrule,  bool showInCalendar,  int? notificationId,  String? linkedEventId,  DateTime? linkedDate,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  List<NoteTag> tags,  List<NoteAttachment> attachments)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NoteItem() when $default != null:
return $default(_that.id,_that.folderId,_that.title,_that.blocks,_that.plainText,_that.colorHex,_that.isPinned,_that.reminderAt,_that.reminderRrule,_that.showInCalendar,_that.notificationId,_that.linkedEventId,_that.linkedDate,_that.isArchived,_that.createdAt,_that.updatedAt,_that.tags,_that.attachments);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? folderId,  String title,  List<NoteBlock> blocks,  String plainText,  int? colorHex,  bool isPinned,  DateTime? reminderAt,  String? reminderRrule,  bool showInCalendar,  int? notificationId,  String? linkedEventId,  DateTime? linkedDate,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  List<NoteTag> tags,  List<NoteAttachment> attachments)  $default,) {final _that = this;
switch (_that) {
case _NoteItem():
return $default(_that.id,_that.folderId,_that.title,_that.blocks,_that.plainText,_that.colorHex,_that.isPinned,_that.reminderAt,_that.reminderRrule,_that.showInCalendar,_that.notificationId,_that.linkedEventId,_that.linkedDate,_that.isArchived,_that.createdAt,_that.updatedAt,_that.tags,_that.attachments);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? folderId,  String title,  List<NoteBlock> blocks,  String plainText,  int? colorHex,  bool isPinned,  DateTime? reminderAt,  String? reminderRrule,  bool showInCalendar,  int? notificationId,  String? linkedEventId,  DateTime? linkedDate,  bool isArchived,  DateTime createdAt,  DateTime updatedAt,  List<NoteTag> tags,  List<NoteAttachment> attachments)?  $default,) {final _that = this;
switch (_that) {
case _NoteItem() when $default != null:
return $default(_that.id,_that.folderId,_that.title,_that.blocks,_that.plainText,_that.colorHex,_that.isPinned,_that.reminderAt,_that.reminderRrule,_that.showInCalendar,_that.notificationId,_that.linkedEventId,_that.linkedDate,_that.isArchived,_that.createdAt,_that.updatedAt,_that.tags,_that.attachments);case _:
  return null;

}
}

}

/// @nodoc


class _NoteItem extends NoteItem {
  const _NoteItem({required this.id, this.folderId, required this.title,  List<NoteBlock> blocks = const <NoteBlock>[], this.plainText = '', this.colorHex, this.isPinned = false, this.reminderAt, this.reminderRrule, this.showInCalendar = true, this.notificationId, this.linkedEventId, this.linkedDate, this.isArchived = false, required this.createdAt, required this.updatedAt,  List<NoteTag> tags = const <NoteTag>[],  List<NoteAttachment> attachments = const <NoteAttachment>[]}): _blocks = blocks,_tags = tags,_attachments = attachments,super._();
  

@override final  String id;
@override final  String? folderId;
@override final  String title;
 final  List<NoteBlock> _blocks;
@override@JsonKey() List<NoteBlock> get blocks {
  if (_blocks is EqualUnmodifiableListView) return _blocks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_blocks);
}

@override@JsonKey() final  String plainText;
@override final  int? colorHex;
@override@JsonKey() final  bool isPinned;
@override final  DateTime? reminderAt;
@override final  String? reminderRrule;
@override@JsonKey() final  bool showInCalendar;
@override final  int? notificationId;
@override final  String? linkedEventId;
@override final  DateTime? linkedDate;
@override@JsonKey() final  bool isArchived;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<NoteTag> _tags;
@override@JsonKey() List<NoteTag> get tags {
  if (_tags is EqualUnmodifiableListView) return _tags;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_tags);
}

 final  List<NoteAttachment> _attachments;
@override@JsonKey() List<NoteAttachment> get attachments {
  if (_attachments is EqualUnmodifiableListView) return _attachments;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_attachments);
}


/// Create a copy of NoteItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NoteItemCopyWith<_NoteItem> get copyWith => __$NoteItemCopyWithImpl<_NoteItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NoteItem&&(identical(other.id, id) || other.id == id)&&(identical(other.folderId, folderId) || other.folderId == folderId)&&(identical(other.title, title) || other.title == title)&&const DeepCollectionEquality().equals(other.blocks, _blocks)&&(identical(other.plainText, plainText) || other.plainText == plainText)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.isPinned, isPinned) || other.isPinned == isPinned)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.reminderRrule, reminderRrule) || other.reminderRrule == reminderRrule)&&(identical(other.showInCalendar, showInCalendar) || other.showInCalendar == showInCalendar)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.linkedEventId, linkedEventId) || other.linkedEventId == linkedEventId)&&(identical(other.linkedDate, linkedDate) || other.linkedDate == linkedDate)&&(identical(other.isArchived, isArchived) || other.isArchived == isArchived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.tags, _tags)&&const DeepCollectionEquality().equals(other.attachments, _attachments));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,folderId,title,const DeepCollectionEquality().hash(_blocks),plainText,colorHex,isPinned,reminderAt,reminderRrule,showInCalendar,notificationId,linkedEventId,linkedDate,isArchived,createdAt,updatedAt,const DeepCollectionEquality().hash(_tags),const DeepCollectionEquality().hash(_attachments));
}

@override
String toString() {
    return 'NoteItem(id: $id, folderId: $folderId, title: $title, blocks: $blocks, plainText: $plainText, colorHex: $colorHex, isPinned: $isPinned, reminderAt: $reminderAt, reminderRrule: $reminderRrule, showInCalendar: $showInCalendar, notificationId: $notificationId, linkedEventId: $linkedEventId, linkedDate: $linkedDate, isArchived: $isArchived, createdAt: $createdAt, updatedAt: $updatedAt, tags: $tags, attachments: $attachments)';
}


}

/// @nodoc
abstract mixin class _$NoteItemCopyWith<$Res> implements $NoteItemCopyWith<$Res> {
  factory _$NoteItemCopyWith(_NoteItem value, $Res Function(_NoteItem) _then) = __$NoteItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String? folderId, String title, List<NoteBlock> blocks, String plainText, int? colorHex, bool isPinned, DateTime? reminderAt, String? reminderRrule, bool showInCalendar, int? notificationId, String? linkedEventId, DateTime? linkedDate, bool isArchived, DateTime createdAt, DateTime updatedAt, List<NoteTag> tags, List<NoteAttachment> attachments
});




}
/// @nodoc
class __$NoteItemCopyWithImpl<$Res>
    implements _$NoteItemCopyWith<$Res> {
  __$NoteItemCopyWithImpl(this._self, this._then);

  final _NoteItem _self;
  final $Res Function(_NoteItem) _then;

/// Create a copy of NoteItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? folderId = freezed,Object? title = null,Object? blocks = null,Object? plainText = null,Object? colorHex = freezed,Object? isPinned = null,Object? reminderAt = freezed,Object? reminderRrule = freezed,Object? showInCalendar = null,Object? notificationId = freezed,Object? linkedEventId = freezed,Object? linkedDate = freezed,Object? isArchived = null,Object? createdAt = null,Object? updatedAt = null,Object? tags = null,Object? attachments = null,}) {
  return _then(_NoteItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,folderId: freezed == folderId ? _self.folderId : folderId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,blocks: null == blocks ? _self._blocks : blocks // ignore: cast_nullable_to_non_nullable
as List<NoteBlock>,plainText: null == plainText ? _self.plainText : plainText // ignore: cast_nullable_to_non_nullable
as String,colorHex: freezed == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int?,isPinned: null == isPinned ? _self.isPinned : isPinned // ignore: cast_nullable_to_non_nullable
as bool,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,reminderRrule: freezed == reminderRrule ? _self.reminderRrule : reminderRrule // ignore: cast_nullable_to_non_nullable
as String?,showInCalendar: null == showInCalendar ? _self.showInCalendar : showInCalendar // ignore: cast_nullable_to_non_nullable
as bool,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int?,linkedEventId: freezed == linkedEventId ? _self.linkedEventId : linkedEventId // ignore: cast_nullable_to_non_nullable
as String?,linkedDate: freezed == linkedDate ? _self.linkedDate : linkedDate // ignore: cast_nullable_to_non_nullable
as DateTime?,isArchived: null == isArchived ? _self.isArchived : isArchived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,tags: null == tags ? _self._tags : tags // ignore: cast_nullable_to_non_nullable
as List<NoteTag>,attachments: null == attachments ? _self._attachments : attachments // ignore: cast_nullable_to_non_nullable
as List<NoteAttachment>,
  ));
}


}

// dart format on
