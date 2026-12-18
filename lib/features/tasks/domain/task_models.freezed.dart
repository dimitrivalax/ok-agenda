// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task_models.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;
/// @nodoc
mixin _$TaskList {

 String get id; String get name; int get colorHex; String get iconName; int get sortOrder; DateTime get createdAt;
/// Create a copy of TaskList
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskListCopyWith<TaskList> get copyWith => _$TaskListCopyWithImpl<TaskList>(this as TaskList, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskList;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskList&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.colorHex, _this.colorHex) || other.colorHex == _this.colorHex)&&(identical(other.iconName, _this.iconName) || other.iconName == _this.iconName)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}


@override
int get hashCode {
  final _this = this as TaskList;
  return Object.hash(runtimeType,_this.id,_this.name,_this.colorHex,_this.iconName,_this.sortOrder,_this.createdAt);
}

@override
String toString() {
  final _this = this as TaskList;
  return 'TaskList(id: ${_this.id}, name: ${_this.name}, colorHex: ${_this.colorHex}, iconName: ${_this.iconName}, sortOrder: ${_this.sortOrder}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $TaskListCopyWith<$Res>  {
  factory $TaskListCopyWith(TaskList value, $Res Function(TaskList) _then) = _$TaskListCopyWithImpl;
@useResult
$Res call({
 String id, String name, int colorHex, String iconName, int sortOrder, DateTime createdAt
});




}
/// @nodoc
class _$TaskListCopyWithImpl<$Res>
    implements $TaskListCopyWith<$Res> {
  _$TaskListCopyWithImpl(this._self, this._then);

  final TaskList _self;
  final $Res Function(TaskList) _then;

/// Create a copy of TaskList
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? iconName = null,Object? sortOrder = null,Object? createdAt = null,}) {
  return _then(TaskList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskList].
extension TaskListPatterns on TaskList {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskList value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskList() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskList value)  $default,){
final _that = this;
switch (_that) {
case _TaskList():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskList value)?  $default,){
final _that = this;
switch (_that) {
case _TaskList() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  String iconName,  int sortOrder,  DateTime createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskList() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.iconName,_that.sortOrder,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int colorHex,  String iconName,  int sortOrder,  DateTime createdAt)  $default,) {final _that = this;
switch (_that) {
case _TaskList():
return $default(_that.id,_that.name,_that.colorHex,_that.iconName,_that.sortOrder,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int colorHex,  String iconName,  int sortOrder,  DateTime createdAt)?  $default,) {final _that = this;
switch (_that) {
case _TaskList() when $default != null:
return $default(_that.id,_that.name,_that.colorHex,_that.iconName,_that.sortOrder,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc


class _TaskList implements TaskList {
  const _TaskList({required this.id, required this.name, required this.colorHex, required this.iconName, this.sortOrder = 0, required this.createdAt});
  

@override final  String id;
@override final  String name;
@override final  int colorHex;
@override final  String iconName;
@override@JsonKey() final  int sortOrder;
@override final  DateTime createdAt;

/// Create a copy of TaskList
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskListCopyWith<_TaskList> get copyWith => __$TaskListCopyWithImpl<_TaskList>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskList&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.colorHex, colorHex) || other.colorHex == colorHex)&&(identical(other.iconName, iconName) || other.iconName == iconName)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,name,colorHex,iconName,sortOrder,createdAt);
}

@override
String toString() {
    return 'TaskList(id: $id, name: $name, colorHex: $colorHex, iconName: $iconName, sortOrder: $sortOrder, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$TaskListCopyWith<$Res> implements $TaskListCopyWith<$Res> {
  factory _$TaskListCopyWith(_TaskList value, $Res Function(_TaskList) _then) = __$TaskListCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int colorHex, String iconName, int sortOrder, DateTime createdAt
});




}
/// @nodoc
class __$TaskListCopyWithImpl<$Res>
    implements _$TaskListCopyWith<$Res> {
  __$TaskListCopyWithImpl(this._self, this._then);

  final _TaskList _self;
  final $Res Function(_TaskList) _then;

/// Create a copy of TaskList
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? colorHex = null,Object? iconName = null,Object? sortOrder = null,Object? createdAt = null,}) {
  return _then(_TaskList(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,colorHex: null == colorHex ? _self.colorHex : colorHex // ignore: cast_nullable_to_non_nullable
as int,iconName: null == iconName ? _self.iconName : iconName // ignore: cast_nullable_to_non_nullable
as String,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}


}

/// @nodoc
mixin _$SubTask {

 String get id; String get taskId; String get title; bool get isCompleted; int get sortOrder;
/// Create a copy of SubTask
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SubTaskCopyWith<SubTask> get copyWith => _$SubTaskCopyWithImpl<SubTask>(this as SubTask, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as SubTask;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SubTask&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.taskId, _this.taskId) || other.taskId == _this.taskId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder));
}


@override
int get hashCode {
  final _this = this as SubTask;
  return Object.hash(runtimeType,_this.id,_this.taskId,_this.title,_this.isCompleted,_this.sortOrder);
}

@override
String toString() {
  final _this = this as SubTask;
  return 'SubTask(id: ${_this.id}, taskId: ${_this.taskId}, title: ${_this.title}, isCompleted: ${_this.isCompleted}, sortOrder: ${_this.sortOrder})';
}


}

/// @nodoc
abstract mixin class $SubTaskCopyWith<$Res>  {
  factory $SubTaskCopyWith(SubTask value, $Res Function(SubTask) _then) = _$SubTaskCopyWithImpl;
@useResult
$Res call({
 String id, String taskId, String title, bool isCompleted, int sortOrder
});




}
/// @nodoc
class _$SubTaskCopyWithImpl<$Res>
    implements $SubTaskCopyWith<$Res> {
  _$SubTaskCopyWithImpl(this._self, this._then);

  final SubTask _self;
  final $Res Function(SubTask) _then;

/// Create a copy of SubTask
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? taskId = null,Object? title = null,Object? isCompleted = null,Object? sortOrder = null,}) {
  return _then(SubTask(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SubTask].
extension SubTaskPatterns on SubTask {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SubTask value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SubTask() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SubTask value)  $default,){
final _that = this;
switch (_that) {
case _SubTask():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SubTask value)?  $default,){
final _that = this;
switch (_that) {
case _SubTask() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String taskId,  String title,  bool isCompleted,  int sortOrder)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SubTask() when $default != null:
return $default(_that.id,_that.taskId,_that.title,_that.isCompleted,_that.sortOrder);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String taskId,  String title,  bool isCompleted,  int sortOrder)  $default,) {final _that = this;
switch (_that) {
case _SubTask():
return $default(_that.id,_that.taskId,_that.title,_that.isCompleted,_that.sortOrder);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String taskId,  String title,  bool isCompleted,  int sortOrder)?  $default,) {final _that = this;
switch (_that) {
case _SubTask() when $default != null:
return $default(_that.id,_that.taskId,_that.title,_that.isCompleted,_that.sortOrder);case _:
  return null;

}
}

}

/// @nodoc


class _SubTask implements SubTask {
  const _SubTask({required this.id, required this.taskId, required this.title, this.isCompleted = false, this.sortOrder = 0});
  

@override final  String id;
@override final  String taskId;
@override final  String title;
@override@JsonKey() final  bool isCompleted;
@override@JsonKey() final  int sortOrder;

/// Create a copy of SubTask
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SubTaskCopyWith<_SubTask> get copyWith => __$SubTaskCopyWithImpl<_SubTask>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SubTask&&(identical(other.id, id) || other.id == id)&&(identical(other.taskId, taskId) || other.taskId == taskId)&&(identical(other.title, title) || other.title == title)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,taskId,title,isCompleted,sortOrder);
}

@override
String toString() {
    return 'SubTask(id: $id, taskId: $taskId, title: $title, isCompleted: $isCompleted, sortOrder: $sortOrder)';
}


}

/// @nodoc
abstract mixin class _$SubTaskCopyWith<$Res> implements $SubTaskCopyWith<$Res> {
  factory _$SubTaskCopyWith(_SubTask value, $Res Function(_SubTask) _then) = __$SubTaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String taskId, String title, bool isCompleted, int sortOrder
});




}
/// @nodoc
class __$SubTaskCopyWithImpl<$Res>
    implements _$SubTaskCopyWith<$Res> {
  __$SubTaskCopyWithImpl(this._self, this._then);

  final _SubTask _self;
  final $Res Function(_SubTask) _then;

/// Create a copy of SubTask
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? taskId = null,Object? title = null,Object? isCompleted = null,Object? sortOrder = null,}) {
  return _then(_SubTask(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,taskId: null == taskId ? _self.taskId : taskId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

/// @nodoc
mixin _$TaskItem {

 String get id; String? get listId; String get title; String? get description; bool get isCompleted; DateTime? get completedAt; DateTime? get dueAt; bool get hasDueTime; DateTime? get reminderAt; int? get notificationId; String? get rrule; EventPriority get priority; int get sortOrder; DateTime get createdAt; DateTime get updatedAt; List<SubTask> get subtasks;
/// Create a copy of TaskItem
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskItemCopyWith<TaskItem> get copyWith => _$TaskItemCopyWithImpl<TaskItem>(this as TaskItem, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as TaskItem;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskItem&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.listId, _this.listId) || other.listId == _this.listId)&&(identical(other.title, _this.title) || other.title == _this.title)&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.isCompleted, _this.isCompleted) || other.isCompleted == _this.isCompleted)&&(identical(other.completedAt, _this.completedAt) || other.completedAt == _this.completedAt)&&(identical(other.dueAt, _this.dueAt) || other.dueAt == _this.dueAt)&&(identical(other.hasDueTime, _this.hasDueTime) || other.hasDueTime == _this.hasDueTime)&&(identical(other.reminderAt, _this.reminderAt) || other.reminderAt == _this.reminderAt)&&(identical(other.notificationId, _this.notificationId) || other.notificationId == _this.notificationId)&&(identical(other.rrule, _this.rrule) || other.rrule == _this.rrule)&&(identical(other.priority, _this.priority) || other.priority == _this.priority)&&(identical(other.sortOrder, _this.sortOrder) || other.sortOrder == _this.sortOrder)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&const DeepCollectionEquality().equals(other.subtasks, _this.subtasks));
}


@override
int get hashCode {
  final _this = this as TaskItem;
  return Object.hash(runtimeType,_this.id,_this.listId,_this.title,_this.description,_this.isCompleted,_this.completedAt,_this.dueAt,_this.hasDueTime,_this.reminderAt,_this.notificationId,_this.rrule,_this.priority,_this.sortOrder,_this.createdAt,_this.updatedAt,const DeepCollectionEquality().hash(_this.subtasks));
}

@override
String toString() {
  final _this = this as TaskItem;
  return 'TaskItem(id: ${_this.id}, listId: ${_this.listId}, title: ${_this.title}, description: ${_this.description}, isCompleted: ${_this.isCompleted}, completedAt: ${_this.completedAt}, dueAt: ${_this.dueAt}, hasDueTime: ${_this.hasDueTime}, reminderAt: ${_this.reminderAt}, notificationId: ${_this.notificationId}, rrule: ${_this.rrule}, priority: ${_this.priority}, sortOrder: ${_this.sortOrder}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, subtasks: ${_this.subtasks})';
}


}

/// @nodoc
abstract mixin class $TaskItemCopyWith<$Res>  {
  factory $TaskItemCopyWith(TaskItem value, $Res Function(TaskItem) _then) = _$TaskItemCopyWithImpl;
@useResult
$Res call({
 String id, String? listId, String title, String? description, bool isCompleted, DateTime? completedAt, DateTime? dueAt, bool hasDueTime, DateTime? reminderAt, int? notificationId, String? rrule, EventPriority priority, int sortOrder, DateTime createdAt, DateTime updatedAt, List<SubTask> subtasks
});




}
/// @nodoc
class _$TaskItemCopyWithImpl<$Res>
    implements $TaskItemCopyWith<$Res> {
  _$TaskItemCopyWithImpl(this._self, this._then);

  final TaskItem _self;
  final $Res Function(TaskItem) _then;

/// Create a copy of TaskItem
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? listId = freezed,Object? title = null,Object? description = freezed,Object? isCompleted = null,Object? completedAt = freezed,Object? dueAt = freezed,Object? hasDueTime = null,Object? reminderAt = freezed,Object? notificationId = freezed,Object? rrule = freezed,Object? priority = null,Object? sortOrder = null,Object? createdAt = null,Object? updatedAt = null,Object? subtasks = null,}) {
  return _then(TaskItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: freezed == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasDueTime: null == hasDueTime ? _self.hasDueTime : hasDueTime // ignore: cast_nullable_to_non_nullable
as bool,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int?,rrule: freezed == rrule ? _self.rrule : rrule // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,subtasks: null == subtasks ? _self.subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<SubTask>,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskItem].
extension TaskItemPatterns on TaskItem {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskItem value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskItem() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskItem value)  $default,){
final _that = this;
switch (_that) {
case _TaskItem():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskItem value)?  $default,){
final _that = this;
switch (_that) {
case _TaskItem() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String? listId,  String title,  String? description,  bool isCompleted,  DateTime? completedAt,  DateTime? dueAt,  bool hasDueTime,  DateTime? reminderAt,  int? notificationId,  String? rrule,  EventPriority priority,  int sortOrder,  DateTime createdAt,  DateTime updatedAt,  List<SubTask> subtasks)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskItem() when $default != null:
return $default(_that.id,_that.listId,_that.title,_that.description,_that.isCompleted,_that.completedAt,_that.dueAt,_that.hasDueTime,_that.reminderAt,_that.notificationId,_that.rrule,_that.priority,_that.sortOrder,_that.createdAt,_that.updatedAt,_that.subtasks);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String? listId,  String title,  String? description,  bool isCompleted,  DateTime? completedAt,  DateTime? dueAt,  bool hasDueTime,  DateTime? reminderAt,  int? notificationId,  String? rrule,  EventPriority priority,  int sortOrder,  DateTime createdAt,  DateTime updatedAt,  List<SubTask> subtasks)  $default,) {final _that = this;
switch (_that) {
case _TaskItem():
return $default(_that.id,_that.listId,_that.title,_that.description,_that.isCompleted,_that.completedAt,_that.dueAt,_that.hasDueTime,_that.reminderAt,_that.notificationId,_that.rrule,_that.priority,_that.sortOrder,_that.createdAt,_that.updatedAt,_that.subtasks);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String? listId,  String title,  String? description,  bool isCompleted,  DateTime? completedAt,  DateTime? dueAt,  bool hasDueTime,  DateTime? reminderAt,  int? notificationId,  String? rrule,  EventPriority priority,  int sortOrder,  DateTime createdAt,  DateTime updatedAt,  List<SubTask> subtasks)?  $default,) {final _that = this;
switch (_that) {
case _TaskItem() when $default != null:
return $default(_that.id,_that.listId,_that.title,_that.description,_that.isCompleted,_that.completedAt,_that.dueAt,_that.hasDueTime,_that.reminderAt,_that.notificationId,_that.rrule,_that.priority,_that.sortOrder,_that.createdAt,_that.updatedAt,_that.subtasks);case _:
  return null;

}
}

}

/// @nodoc


class _TaskItem extends TaskItem {
  const _TaskItem({required this.id, this.listId, required this.title, this.description, this.isCompleted = false, this.completedAt, this.dueAt, this.hasDueTime = false, this.reminderAt, this.notificationId, this.rrule, this.priority = EventPriority.medium, this.sortOrder = 0, required this.createdAt, required this.updatedAt,  List<SubTask> subtasks = const <SubTask>[]}): _subtasks = subtasks,super._();
  

@override final  String id;
@override final  String? listId;
@override final  String title;
@override final  String? description;
@override@JsonKey() final  bool isCompleted;
@override final  DateTime? completedAt;
@override final  DateTime? dueAt;
@override@JsonKey() final  bool hasDueTime;
@override final  DateTime? reminderAt;
@override final  int? notificationId;
@override final  String? rrule;
@override@JsonKey() final  EventPriority priority;
@override@JsonKey() final  int sortOrder;
@override final  DateTime createdAt;
@override final  DateTime updatedAt;
 final  List<SubTask> _subtasks;
@override@JsonKey() List<SubTask> get subtasks {
  if (_subtasks is EqualUnmodifiableListView) return _subtasks;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_subtasks);
}


/// Create a copy of TaskItem
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskItemCopyWith<_TaskItem> get copyWith => __$TaskItemCopyWithImpl<_TaskItem>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskItem&&(identical(other.id, id) || other.id == id)&&(identical(other.listId, listId) || other.listId == listId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.isCompleted, isCompleted) || other.isCompleted == isCompleted)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.dueAt, dueAt) || other.dueAt == dueAt)&&(identical(other.hasDueTime, hasDueTime) || other.hasDueTime == hasDueTime)&&(identical(other.reminderAt, reminderAt) || other.reminderAt == reminderAt)&&(identical(other.notificationId, notificationId) || other.notificationId == notificationId)&&(identical(other.rrule, rrule) || other.rrule == rrule)&&(identical(other.priority, priority) || other.priority == priority)&&(identical(other.sortOrder, sortOrder) || other.sortOrder == sortOrder)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&const DeepCollectionEquality().equals(other.subtasks, _subtasks));
}


@override
int get hashCode {
    return Object.hash(runtimeType,id,listId,title,description,isCompleted,completedAt,dueAt,hasDueTime,reminderAt,notificationId,rrule,priority,sortOrder,createdAt,updatedAt,const DeepCollectionEquality().hash(_subtasks));
}

@override
String toString() {
    return 'TaskItem(id: $id, listId: $listId, title: $title, description: $description, isCompleted: $isCompleted, completedAt: $completedAt, dueAt: $dueAt, hasDueTime: $hasDueTime, reminderAt: $reminderAt, notificationId: $notificationId, rrule: $rrule, priority: $priority, sortOrder: $sortOrder, createdAt: $createdAt, updatedAt: $updatedAt, subtasks: $subtasks)';
}


}

/// @nodoc
abstract mixin class _$TaskItemCopyWith<$Res> implements $TaskItemCopyWith<$Res> {
  factory _$TaskItemCopyWith(_TaskItem value, $Res Function(_TaskItem) _then) = __$TaskItemCopyWithImpl;
@override @useResult
$Res call({
 String id, String? listId, String title, String? description, bool isCompleted, DateTime? completedAt, DateTime? dueAt, bool hasDueTime, DateTime? reminderAt, int? notificationId, String? rrule, EventPriority priority, int sortOrder, DateTime createdAt, DateTime updatedAt, List<SubTask> subtasks
});




}
/// @nodoc
class __$TaskItemCopyWithImpl<$Res>
    implements _$TaskItemCopyWith<$Res> {
  __$TaskItemCopyWithImpl(this._self, this._then);

  final _TaskItem _self;
  final $Res Function(_TaskItem) _then;

/// Create a copy of TaskItem
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? listId = freezed,Object? title = null,Object? description = freezed,Object? isCompleted = null,Object? completedAt = freezed,Object? dueAt = freezed,Object? hasDueTime = null,Object? reminderAt = freezed,Object? notificationId = freezed,Object? rrule = freezed,Object? priority = null,Object? sortOrder = null,Object? createdAt = null,Object? updatedAt = null,Object? subtasks = null,}) {
  return _then(_TaskItem(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,listId: freezed == listId ? _self.listId : listId // ignore: cast_nullable_to_non_nullable
as String?,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,isCompleted: null == isCompleted ? _self.isCompleted : isCompleted // ignore: cast_nullable_to_non_nullable
as bool,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,dueAt: freezed == dueAt ? _self.dueAt : dueAt // ignore: cast_nullable_to_non_nullable
as DateTime?,hasDueTime: null == hasDueTime ? _self.hasDueTime : hasDueTime // ignore: cast_nullable_to_non_nullable
as bool,reminderAt: freezed == reminderAt ? _self.reminderAt : reminderAt // ignore: cast_nullable_to_non_nullable
as DateTime?,notificationId: freezed == notificationId ? _self.notificationId : notificationId // ignore: cast_nullable_to_non_nullable
as int?,rrule: freezed == rrule ? _self.rrule : rrule // ignore: cast_nullable_to_non_nullable
as String?,priority: null == priority ? _self.priority : priority // ignore: cast_nullable_to_non_nullable
as EventPriority,sortOrder: null == sortOrder ? _self.sortOrder : sortOrder // ignore: cast_nullable_to_non_nullable
as int,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime,subtasks: null == subtasks ? _self._subtasks : subtasks // ignore: cast_nullable_to_non_nullable
as List<SubTask>,
  ));
}


}

// dart format on
