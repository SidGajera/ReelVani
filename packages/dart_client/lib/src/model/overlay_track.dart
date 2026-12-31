//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:reelvani_api/src/model/tailored_for_mark.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'overlay_track.g.dart';

/// OverlayTrack
///
/// Properties:
/// * [logoAssetId] 
/// * [logoPosition] 
/// * [tailoredForMark] 
@BuiltValue()
abstract class OverlayTrack implements Built<OverlayTrack, OverlayTrackBuilder> {
  @BuiltValueField(wireName: r'logo_asset_id')
  String? get logoAssetId;

  @BuiltValueField(wireName: r'logo_position')
  OverlayTrackLogoPositionEnum? get logoPosition;
  // enum logoPositionEnum {  top_left,  top_right,  bottom_left,  bottom_right,  none,  };

  @BuiltValueField(wireName: r'tailored_for_mark')
  TailoredForMark? get tailoredForMark;

  OverlayTrack._();

  factory OverlayTrack([void updates(OverlayTrackBuilder b)]) = _$OverlayTrack;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OverlayTrackBuilder b) => b
      ..logoPosition = OverlayTrackLogoPositionEnum.valueOf('top_right');

  @BuiltValueSerializer(custom: true)
  static Serializer<OverlayTrack> get serializer => _$OverlayTrackSerializer();
}

class _$OverlayTrackSerializer implements PrimitiveSerializer<OverlayTrack> {
  @override
  final Iterable<Type> types = const [OverlayTrack, _$OverlayTrack];

  @override
  final String wireName = r'OverlayTrack';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OverlayTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.logoAssetId != null) {
      yield r'logo_asset_id';
      yield serializers.serialize(
        object.logoAssetId,
        specifiedType: const FullType.nullable(String),
      );
    }
    if (object.logoPosition != null) {
      yield r'logo_position';
      yield serializers.serialize(
        object.logoPosition,
        specifiedType: const FullType(OverlayTrackLogoPositionEnum),
      );
    }
    if (object.tailoredForMark != null) {
      yield r'tailored_for_mark';
      yield serializers.serialize(
        object.tailoredForMark,
        specifiedType: const FullType(TailoredForMark),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OverlayTrack object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OverlayTrackBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'logo_asset_id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.logoAssetId = valueDes;
          break;
        case r'logo_position':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(OverlayTrackLogoPositionEnum),
          ) as OverlayTrackLogoPositionEnum?;
          if (valueDes == null) continue;
          result.logoPosition = valueDes;
          break;
        case r'tailored_for_mark':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(TailoredForMark),
          ) as TailoredForMark?;
          if (valueDes == null) continue;
          result.tailoredForMark.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OverlayTrack deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OverlayTrackBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class OverlayTrackLogoPositionEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'top_left')
  static const OverlayTrackLogoPositionEnum topLeft = _$overlayTrackLogoPositionEnum_topLeft;
  @BuiltValueEnumConst(wireName: r'top_right')
  static const OverlayTrackLogoPositionEnum topRight = _$overlayTrackLogoPositionEnum_topRight;
  @BuiltValueEnumConst(wireName: r'bottom_left')
  static const OverlayTrackLogoPositionEnum bottomLeft = _$overlayTrackLogoPositionEnum_bottomLeft;
  @BuiltValueEnumConst(wireName: r'bottom_right')
  static const OverlayTrackLogoPositionEnum bottomRight = _$overlayTrackLogoPositionEnum_bottomRight;
  @BuiltValueEnumConst(wireName: r'none')
  static const OverlayTrackLogoPositionEnum none = _$overlayTrackLogoPositionEnum_none;

  static Serializer<OverlayTrackLogoPositionEnum> get serializer => _$overlayTrackLogoPositionEnumSerializer;

  const OverlayTrackLogoPositionEnum._(String name): super(name);

  static BuiltSet<OverlayTrackLogoPositionEnum> get values => _$overlayTrackLogoPositionEnumValues;
  static OverlayTrackLogoPositionEnum valueOf(String name) => _$overlayTrackLogoPositionEnumValueOf(name);
}

