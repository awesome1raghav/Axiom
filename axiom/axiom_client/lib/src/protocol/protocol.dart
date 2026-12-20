/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_type_check

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:axiom_client/src/protocol/assist/visual_match.dart'
    as _i890xzye;
import 'package:axiom_client/src/protocol/inspection/inspection_entry.dart'
    as _ijzi94vn;
import 'package:axiom_client/src/protocol/motion_standing.dart' as _iwyp36nw;
import 'package:axiom_client/src/protocol/workspace/package_observation.dart'
    as _i8fnj3lu;
import 'package:axiom_client/src/protocol/workspace/workspace_summary.dart'
    as _idmr1u5f;
import 'package:serverpod_auth_core_client/serverpod_auth_core_client.dart'
    as _iacc;
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    as _iaic;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import 'access_request.dart' as _iedvxlxo;
import 'assist/assist_failure.dart' as _i0y425vo;
import 'assist/provider_connections.dart' as _i26x095g;
import 'assist/visual_match.dart' as _iq6t0htb;
import 'greetings/greeting.dart' as _izw8z7ou;
import 'inspection/catalog_component.dart' as _iurfgstf;
import 'inspection/catalog_guide.dart' as _istvt7fh;
import 'inspection/catalog_reference.dart' as _it0iish0;
import 'inspection/catalog_relation.dart' as _ikjqikef;
import 'inspection/catalog_source.dart' as _irz4gkx3;
import 'inspection/catalog_step.dart' as _imu5qudt;
import 'inspection/inspection_answer.dart' as _ifrbrqle;
import 'inspection/inspection_capture.dart' as _i7txxcnl;
import 'inspection/inspection_catalog.dart' as _im0ml471;
import 'inspection/inspection_content.dart' as _i3nc6a1o;
import 'inspection/inspection_entry.dart' as _i5k6x29e;
import 'inspection/inspection_evidence.dart' as _idiqdnd5;
import 'inspection/inspection_failure.dart' as _ir2nyh8r;
import 'inspection/inspection_match.dart' as _iach56b3;
import 'inspection/inspection_measurement.dart' as _isytsei7;
import 'inspection/inspection_turn.dart' as _iw0ht0ul;
import 'motion_challenge.dart' as _ijagob8n;
import 'motion_rejected.dart' as _i2dfe1yp;
import 'motion_run.dart' as _iijshpzi;
import 'motion_standing.dart' as _ifw3khwt;
import 'reconstruction/reconstruction_failure.dart' as _isor8b8y;
import 'reconstruction/reconstruction_job.dart' as _izqa0ebx;
import 'scan/equipment_record.dart' as _iapimher;
import 'scan/product_lot.dart' as _i0hf1cok;
import 'scan/scan_evidence.dart' as _io2s7vu4;
import 'scan/scan_failure.dart' as _ifrtf0xw;
import 'scan/scan_product.dart' as _i94g6k52;
import 'scan/scan_resolution.dart' as _igq7rj3r;
import 'voice/lot_expiry_answer.dart' as _iprmmzzi;
import 'voice/lot_expiry_entry.dart' as _i1s0ba0e;
import 'workspace/date_candidate.dart' as _isypbpqw;
import 'workspace/package_observation.dart' as _iknng8jy;
import 'workspace/workspace.dart' as _izu1j8fh;
import 'workspace/workspace_event.dart' as _i70pj6je;
import 'workspace/workspace_failure.dart' as _izkarupd;
import 'workspace/workspace_invite_code.dart' as _iry9igce;
import 'workspace/workspace_summary.dart' as _ik8kt5z4;
export 'access_request.dart';
export 'assist/assist_failure.dart';
export 'assist/provider_connections.dart';
export 'assist/visual_match.dart';
export 'greetings/greeting.dart';
export 'inspection/catalog_component.dart';
export 'inspection/catalog_guide.dart';
export 'inspection/catalog_reference.dart';
export 'inspection/catalog_relation.dart';
export 'inspection/catalog_source.dart';
export 'inspection/catalog_step.dart';
export 'inspection/inspection_answer.dart';
export 'inspection/inspection_capture.dart';
export 'inspection/inspection_catalog.dart';
export 'inspection/inspection_content.dart';
export 'inspection/inspection_entry.dart';
export 'inspection/inspection_evidence.dart';
export 'inspection/inspection_failure.dart';
export 'inspection/inspection_match.dart';
export 'inspection/inspection_measurement.dart';
export 'inspection/inspection_turn.dart';
export 'motion_challenge.dart';
export 'motion_rejected.dart';
export 'motion_run.dart';
export 'motion_standing.dart';
export 'reconstruction/reconstruction_failure.dart';
export 'reconstruction/reconstruction_job.dart';
export 'scan/equipment_record.dart';
export 'scan/product_lot.dart';
export 'scan/scan_evidence.dart';
export 'scan/scan_failure.dart';
export 'scan/scan_product.dart';
export 'scan/scan_resolution.dart';
export 'voice/lot_expiry_answer.dart';
export 'voice/lot_expiry_entry.dart';
export 'workspace/date_candidate.dart';
export 'workspace/package_observation.dart';
export 'workspace/workspace.dart';
export 'workspace/workspace_event.dart';
export 'workspace/workspace_failure.dart';
export 'workspace/workspace_invite_code.dart';
export 'workspace/workspace_summary.dart';
export 'client.dart';

class Protocol extends _isc.SerializationManager
    implements _isc.ProtocolDeserializationProvider {
  Protocol._();

  factory Protocol() => _instance;

  static final Protocol _instance = Protocol._().._registerHostProtocols();

  @override
  _isc.ProtocolDeserialization get deserializationMetadata =>
      _isc.ProtocolDeserialization.cached(
        this,
        types: const [
          _isc.getType<_iedvxlxo.AccessRequest>,
          _isc.getType<_i0y425vo.AssistFailure>,
          _isc.getType<_i26x095g.ProviderConnections>,
          _isc.getType<_iq6t0htb.VisualMatch>,
          _isc.getType<_izw8z7ou.Greeting>,
          _isc.getType<_iurfgstf.CatalogComponent>,
          _isc.getType<_istvt7fh.CatalogGuide>,
          _isc.getType<_it0iish0.CatalogReference>,
          _isc.getType<_ikjqikef.CatalogRelation>,
          _isc.getType<_irz4gkx3.CatalogSource>,
          _isc.getType<_imu5qudt.CatalogStep>,
          _isc.getType<_ifrbrqle.InspectionAnswer>,
          _isc.getType<_i7txxcnl.InspectionCapture>,
          _isc.getType<_im0ml471.InspectionCatalog>,
          _isc.getType<_i3nc6a1o.InspectionContent>,
          _isc.getType<_i5k6x29e.InspectionEntry>,
          _isc.getType<_idiqdnd5.InspectionEvidence>,
          _isc.getType<_ir2nyh8r.InspectionFailure>,
          _isc.getType<_iach56b3.InspectionMatch>,
          _isc.getType<_isytsei7.InspectionMeasurement>,
          _isc.getType<_iw0ht0ul.InspectionTurn>,
          _isc.getType<_ijagob8n.MotionChallenge>,
          _isc.getType<_i2dfe1yp.MotionRejected>,
          _isc.getType<_iijshpzi.MotionRun>,
          _isc.getType<_ifw3khwt.MotionStanding>,
          _isc.getType<_isor8b8y.ReconstructionFailure>,
          _isc.getType<_izqa0ebx.ReconstructionJob>,
          _isc.getType<_iapimher.EquipmentRecord>,
          _isc.getType<_i0hf1cok.ProductLot>,
          _isc.getType<_io2s7vu4.ScanEvidence>,
          _isc.getType<_ifrtf0xw.ScanFailure>,
          _isc.getType<_i94g6k52.ScanProduct>,
          _isc.getType<_igq7rj3r.ScanResolution>,
          _isc.getType<_iprmmzzi.LotExpiryAnswer>,
          _isc.getType<_i1s0ba0e.LotExpiryEntry>,
          _isc.getType<_isypbpqw.DateCandidate>,
          _isc.getType<_iknng8jy.PackageObservation>,
          _isc.getType<_izu1j8fh.Workspace>,
          _isc.getType<_i70pj6je.WorkspaceEvent>,
          _isc.getType<_izkarupd.WorkspaceFailure>,
          _isc.getType<_iry9igce.WorkspaceInviteCode>,
          _isc.getType<_ik8kt5z4.WorkspaceSummary>,
          _isc.getType<_iedvxlxo.AccessRequest?>,
          _isc.getType<_i0y425vo.AssistFailure?>,
          _isc.getType<_i26x095g.ProviderConnections?>,
          _isc.getType<_iq6t0htb.VisualMatch?>,
          _isc.getType<_izw8z7ou.Greeting?>,
          _isc.getType<_iurfgstf.CatalogComponent?>,
          _isc.getType<_istvt7fh.CatalogGuide?>,
          _isc.getType<_it0iish0.CatalogReference?>,
          _isc.getType<_ikjqikef.CatalogRelation?>,
          _isc.getType<_irz4gkx3.CatalogSource?>,
          _isc.getType<_imu5qudt.CatalogStep?>,
          _isc.getType<_ifrbrqle.InspectionAnswer?>,
          _isc.getType<_i7txxcnl.InspectionCapture?>,
          _isc.getType<_im0ml471.InspectionCatalog?>,
          _isc.getType<_i3nc6a1o.InspectionContent?>,
          _isc.getType<_i5k6x29e.InspectionEntry?>,
          _isc.getType<_idiqdnd5.InspectionEvidence?>,
          _isc.getType<_ir2nyh8r.InspectionFailure?>,
          _isc.getType<_iach56b3.InspectionMatch?>,
          _isc.getType<_isytsei7.InspectionMeasurement?>,
          _isc.getType<_iw0ht0ul.InspectionTurn?>,
          _isc.getType<_ijagob8n.MotionChallenge?>,
          _isc.getType<_i2dfe1yp.MotionRejected?>,
          _isc.getType<_iijshpzi.MotionRun?>,
          _isc.getType<_ifw3khwt.MotionStanding?>,
          _isc.getType<_isor8b8y.ReconstructionFailure?>,
          _isc.getType<_izqa0ebx.ReconstructionJob?>,
          _isc.getType<_iapimher.EquipmentRecord?>,
          _isc.getType<_i0hf1cok.ProductLot?>,
          _isc.getType<_io2s7vu4.ScanEvidence?>,
          _isc.getType<_ifrtf0xw.ScanFailure?>,
          _isc.getType<_i94g6k52.ScanProduct?>,
          _isc.getType<_igq7rj3r.ScanResolution?>,
          _isc.getType<_iprmmzzi.LotExpiryAnswer?>,
          _isc.getType<_i1s0ba0e.LotExpiryEntry?>,
          _isc.getType<_isypbpqw.DateCandidate?>,
          _isc.getType<_iknng8jy.PackageObservation?>,
          _isc.getType<_izu1j8fh.Workspace?>,
          _isc.getType<_i70pj6je.WorkspaceEvent?>,
          _isc.getType<_izkarupd.WorkspaceFailure?>,
          _isc.getType<_iry9igce.WorkspaceInviteCode?>,
          _isc.getType<_ik8kt5z4.WorkspaceSummary?>,
          _isc.getType<List<String>>,
          _isc.getType<List<_ikjqikef.CatalogRelation>>,
          _isc.getType<List<_ikjqikef.CatalogRelation>?>,
          _isc.getType<List<String>?>,
          _isc.getType<List<_imu5qudt.CatalogStep>>,
          _isc.getType<List<_it0iish0.CatalogReference>>,
          _isc.getType<List<_iurfgstf.CatalogComponent>>,
          _isc.getType<List<_irz4gkx3.CatalogSource>>,
          _isc.getType<List<_istvt7fh.CatalogGuide>>,
          _isc.getType<List<_i7txxcnl.InspectionCapture>>,
          _isc.getType<List<_iw0ht0ul.InspectionTurn>>,
          _isc.getType<List<_idiqdnd5.InspectionEvidence>>,
          _isc.getType<List<_isytsei7.InspectionMeasurement>>,
          _isc.getType<List<int>>,
          _isc.getType<List<_i0hf1cok.ProductLot>>,
          _isc.getType<List<_io2s7vu4.ScanEvidence>>,
          _isc.getType<List<_i1s0ba0e.LotExpiryEntry>>,
          _isc.getType<List<_isypbpqw.DateCandidate>>,
          _isc.getType<List<_i890xzye.VisualMatch>>,
          _isc.getType<List<_ijzi94vn.InspectionEntry>>,
          _isc.getType<List<int>>,
          _isc.getType<List<_iwyp36nw.MotionStanding>>,
          _isc.getType<List<_i8fnj3lu.PackageObservation>>,
          _isc.getType<List<_idmr1u5f.WorkspaceSummary>>,
        ],
        modules: const [
          _iaic.Protocol.new,
          _iacc.Protocol.new,
        ],
        classNames: const [
          'AccessRequest',
          'AssistFailure',
          'ProviderConnections',
          'VisualMatch',
          'Greeting',
          'CatalogComponent',
          'CatalogGuide',
          'CatalogReference',
          'CatalogRelation',
          'CatalogSource',
          'CatalogStep',
          'InspectionAnswer',
          'InspectionCapture',
          'InspectionCatalog',
          'InspectionContent',
          'InspectionEntry',
          'InspectionEvidence',
          'InspectionFailure',
          'InspectionMatch',
          'InspectionMeasurement',
          'InspectionTurn',
          'MotionChallenge',
          'MotionRejected',
          'MotionRun',
          'MotionStanding',
          'ReconstructionFailure',
          'ReconstructionJob',
          'EquipmentRecord',
          'ProductLot',
          'ScanEvidence',
          'ScanFailure',
          'ScanProduct',
          'ScanResolution',
          'LotExpiryAnswer',
          'LotExpiryEntry',
          'DateCandidate',
          'PackageObservation',
          'Workspace',
          'WorkspaceEvent',
          'WorkspaceFailure',
          'WorkspaceInviteCode',
          'WorkspaceSummary',
        ],
      );

  static String? getClassNameFromObjectJson(dynamic data) =>
      _isc.ProtocolDeserialization.readClassName(data);

  @override
  T deserialize<T>(
    dynamic data, [
    Type? t,
  ]) {
    t ??= T;
    final rawDataClassName = _isc.ProtocolDeserialization.readClassName(data);
    final dataClassName = rawDataClassName;
    if (dataClassName != null && dataClassName != getClassNameForType(t)) {
      try {
        return deserializeByClassName({
          'className': dataClassName,
          'data': data,
        });
      } on _isc.DeserializationClassNameNotFoundException catch (_) {
        // If the className is not recognized (e.g., older client receiving
        // data with a new subtype), fall back to deserializing without the
        // className, using the expected type T.
      }
    }

    if (t == _iedvxlxo.AccessRequest) {
      return _iedvxlxo.AccessRequest.fromJson(data) as T;
    }
    if (t == _i0y425vo.AssistFailure) {
      return _i0y425vo.AssistFailure.fromJson(data) as T;
    }
    if (t == _i26x095g.ProviderConnections) {
      return _i26x095g.ProviderConnections.fromJson(data) as T;
    }
    if (t == _iq6t0htb.VisualMatch) {
      return _iq6t0htb.VisualMatch.fromJson(data) as T;
    }
    if (t == _izw8z7ou.Greeting) {
      return _izw8z7ou.Greeting.fromJson(data) as T;
    }
    if (t == _iurfgstf.CatalogComponent) {
      return _iurfgstf.CatalogComponent.fromJson(data) as T;
    }
    if (t == _istvt7fh.CatalogGuide) {
      return _istvt7fh.CatalogGuide.fromJson(data) as T;
    }
    if (t == _it0iish0.CatalogReference) {
      return _it0iish0.CatalogReference.fromJson(data) as T;
    }
    if (t == _ikjqikef.CatalogRelation) {
      return _ikjqikef.CatalogRelation.fromJson(data) as T;
    }
    if (t == _irz4gkx3.CatalogSource) {
      return _irz4gkx3.CatalogSource.fromJson(data) as T;
    }
    if (t == _imu5qudt.CatalogStep) {
      return _imu5qudt.CatalogStep.fromJson(data) as T;
    }
    if (t == _ifrbrqle.InspectionAnswer) {
      return _ifrbrqle.InspectionAnswer.fromJson(data) as T;
    }
    if (t == _i7txxcnl.InspectionCapture) {
      return _i7txxcnl.InspectionCapture.fromJson(data) as T;
    }
    if (t == _im0ml471.InspectionCatalog) {
      return _im0ml471.InspectionCatalog.fromJson(data) as T;
    }
    if (t == _i3nc6a1o.InspectionContent) {
      return _i3nc6a1o.InspectionContent.fromJson(data) as T;
    }
    if (t == _i5k6x29e.InspectionEntry) {
      return _i5k6x29e.InspectionEntry.fromJson(data) as T;
    }
    if (t == _idiqdnd5.InspectionEvidence) {
      return _idiqdnd5.InspectionEvidence.fromJson(data) as T;
    }
    if (t == _ir2nyh8r.InspectionFailure) {
      return _ir2nyh8r.InspectionFailure.fromJson(data) as T;
    }
    if (t == _iach56b3.InspectionMatch) {
      return _iach56b3.InspectionMatch.fromJson(data) as T;
    }
    if (t == _isytsei7.InspectionMeasurement) {
      return _isytsei7.InspectionMeasurement.fromJson(data) as T;
    }
    if (t == _iw0ht0ul.InspectionTurn) {
      return _iw0ht0ul.InspectionTurn.fromJson(data) as T;
    }
    if (t == _ijagob8n.MotionChallenge) {
      return _ijagob8n.MotionChallenge.fromJson(data) as T;
    }
    if (t == _i2dfe1yp.MotionRejected) {
      return _i2dfe1yp.MotionRejected.fromJson(data) as T;
    }
    if (t == _iijshpzi.MotionRun) {
      return _iijshpzi.MotionRun.fromJson(data) as T;
    }
    if (t == _ifw3khwt.MotionStanding) {
      return _ifw3khwt.MotionStanding.fromJson(data) as T;
    }
    if (t == _isor8b8y.ReconstructionFailure) {
      return _isor8b8y.ReconstructionFailure.fromJson(data) as T;
    }
    if (t == _izqa0ebx.ReconstructionJob) {
      return _izqa0ebx.ReconstructionJob.fromJson(data) as T;
    }
    if (t == _iapimher.EquipmentRecord) {
      return _iapimher.EquipmentRecord.fromJson(data) as T;
    }
    if (t == _i0hf1cok.ProductLot) {
      return _i0hf1cok.ProductLot.fromJson(data) as T;
    }
    if (t == _io2s7vu4.ScanEvidence) {
      return _io2s7vu4.ScanEvidence.fromJson(data) as T;
    }
    if (t == _ifrtf0xw.ScanFailure) {
      return _ifrtf0xw.ScanFailure.fromJson(data) as T;
    }
    if (t == _i94g6k52.ScanProduct) {
      return _i94g6k52.ScanProduct.fromJson(data) as T;
    }
    if (t == _igq7rj3r.ScanResolution) {
      return _igq7rj3r.ScanResolution.fromJson(data) as T;
    }
    if (t == _iprmmzzi.LotExpiryAnswer) {
      return _iprmmzzi.LotExpiryAnswer.fromJson(data) as T;
    }
    if (t == _i1s0ba0e.LotExpiryEntry) {
      return _i1s0ba0e.LotExpiryEntry.fromJson(data) as T;
    }
    if (t == _isypbpqw.DateCandidate) {
      return _isypbpqw.DateCandidate.fromJson(data) as T;
    }
    if (t == _iknng8jy.PackageObservation) {
      return _iknng8jy.PackageObservation.fromJson(data) as T;
    }
    if (t == _izu1j8fh.Workspace) {
      return _izu1j8fh.Workspace.fromJson(data) as T;
    }
    if (t == _i70pj6je.WorkspaceEvent) {
      return _i70pj6je.WorkspaceEvent.fromJson(data) as T;
    }
    if (t == _izkarupd.WorkspaceFailure) {
      return _izkarupd.WorkspaceFailure.fromJson(data) as T;
    }
    if (t == _iry9igce.WorkspaceInviteCode) {
      return _iry9igce.WorkspaceInviteCode.fromJson(data) as T;
    }
    if (t == _ik8kt5z4.WorkspaceSummary) {
      return _ik8kt5z4.WorkspaceSummary.fromJson(data) as T;
    }
    if (t == _isc.getType<_iedvxlxo.AccessRequest?>()) {
      return (data != null ? _iedvxlxo.AccessRequest.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0y425vo.AssistFailure?>()) {
      return (data != null ? _i0y425vo.AssistFailure.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i26x095g.ProviderConnections?>()) {
      return (data != null
              ? _i26x095g.ProviderConnections.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iq6t0htb.VisualMatch?>()) {
      return (data != null ? _iq6t0htb.VisualMatch.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_izw8z7ou.Greeting?>()) {
      return (data != null ? _izw8z7ou.Greeting.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_iurfgstf.CatalogComponent?>()) {
      return (data != null ? _iurfgstf.CatalogComponent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_istvt7fh.CatalogGuide?>()) {
      return (data != null ? _istvt7fh.CatalogGuide.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_it0iish0.CatalogReference?>()) {
      return (data != null ? _it0iish0.CatalogReference.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ikjqikef.CatalogRelation?>()) {
      return (data != null ? _ikjqikef.CatalogRelation.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_irz4gkx3.CatalogSource?>()) {
      return (data != null ? _irz4gkx3.CatalogSource.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_imu5qudt.CatalogStep?>()) {
      return (data != null ? _imu5qudt.CatalogStep.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifrbrqle.InspectionAnswer?>()) {
      return (data != null ? _ifrbrqle.InspectionAnswer.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i7txxcnl.InspectionCapture?>()) {
      return (data != null ? _i7txxcnl.InspectionCapture.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_im0ml471.InspectionCatalog?>()) {
      return (data != null ? _im0ml471.InspectionCatalog.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i3nc6a1o.InspectionContent?>()) {
      return (data != null ? _i3nc6a1o.InspectionContent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i5k6x29e.InspectionEntry?>()) {
      return (data != null ? _i5k6x29e.InspectionEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_idiqdnd5.InspectionEvidence?>()) {
      return (data != null ? _idiqdnd5.InspectionEvidence.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ir2nyh8r.InspectionFailure?>()) {
      return (data != null ? _ir2nyh8r.InspectionFailure.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iach56b3.InspectionMatch?>()) {
      return (data != null ? _iach56b3.InspectionMatch.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isytsei7.InspectionMeasurement?>()) {
      return (data != null
              ? _isytsei7.InspectionMeasurement.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_iw0ht0ul.InspectionTurn?>()) {
      return (data != null ? _iw0ht0ul.InspectionTurn.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_ijagob8n.MotionChallenge?>()) {
      return (data != null ? _ijagob8n.MotionChallenge.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i2dfe1yp.MotionRejected?>()) {
      return (data != null ? _i2dfe1yp.MotionRejected.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iijshpzi.MotionRun?>()) {
      return (data != null ? _iijshpzi.MotionRun.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifw3khwt.MotionStanding?>()) {
      return (data != null ? _ifw3khwt.MotionStanding.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isor8b8y.ReconstructionFailure?>()) {
      return (data != null
              ? _isor8b8y.ReconstructionFailure.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_izqa0ebx.ReconstructionJob?>()) {
      return (data != null ? _izqa0ebx.ReconstructionJob.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iapimher.EquipmentRecord?>()) {
      return (data != null ? _iapimher.EquipmentRecord.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i0hf1cok.ProductLot?>()) {
      return (data != null ? _i0hf1cok.ProductLot.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_io2s7vu4.ScanEvidence?>()) {
      return (data != null ? _io2s7vu4.ScanEvidence.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_ifrtf0xw.ScanFailure?>()) {
      return (data != null ? _ifrtf0xw.ScanFailure.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i94g6k52.ScanProduct?>()) {
      return (data != null ? _i94g6k52.ScanProduct.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_igq7rj3r.ScanResolution?>()) {
      return (data != null ? _igq7rj3r.ScanResolution.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iprmmzzi.LotExpiryAnswer?>()) {
      return (data != null ? _iprmmzzi.LotExpiryAnswer.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_i1s0ba0e.LotExpiryEntry?>()) {
      return (data != null ? _i1s0ba0e.LotExpiryEntry.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_isypbpqw.DateCandidate?>()) {
      return (data != null ? _isypbpqw.DateCandidate.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iknng8jy.PackageObservation?>()) {
      return (data != null ? _iknng8jy.PackageObservation.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izu1j8fh.Workspace?>()) {
      return (data != null ? _izu1j8fh.Workspace.fromJson(data) : null) as T;
    }
    if (t == _isc.getType<_i70pj6je.WorkspaceEvent?>()) {
      return (data != null ? _i70pj6je.WorkspaceEvent.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_izkarupd.WorkspaceFailure?>()) {
      return (data != null ? _izkarupd.WorkspaceFailure.fromJson(data) : null)
          as T;
    }
    if (t == _isc.getType<_iry9igce.WorkspaceInviteCode?>()) {
      return (data != null
              ? _iry9igce.WorkspaceInviteCode.fromJson(data)
              : null)
          as T;
    }
    if (t == _isc.getType<_ik8kt5z4.WorkspaceSummary?>()) {
      return (data != null ? _ik8kt5z4.WorkspaceSummary.fromJson(data) : null)
          as T;
    }
    if (t == List<String>) {
      return (data as List).map((e) => deserialize<String>(e)).toList() as T;
    }
    if (t == List<_ikjqikef.CatalogRelation>) {
      return (data as List)
              .map((e) => deserialize<_ikjqikef.CatalogRelation>(e))
              .toList()
          as T;
    }
    if (t == _isc.getType<List<_ikjqikef.CatalogRelation>?>()) {
      return (data != null
              ? (data as List)
                    .map((e) => deserialize<_ikjqikef.CatalogRelation>(e))
                    .toList()
              : null)
          as T;
    }
    if (t == _isc.getType<List<String>?>()) {
      return (data != null
              ? (data as List).map((e) => deserialize<String>(e)).toList()
              : null)
          as T;
    }
    if (t == List<_imu5qudt.CatalogStep>) {
      return (data as List)
              .map((e) => deserialize<_imu5qudt.CatalogStep>(e))
              .toList()
          as T;
    }
    if (t == List<_it0iish0.CatalogReference>) {
      return (data as List)
              .map((e) => deserialize<_it0iish0.CatalogReference>(e))
              .toList()
          as T;
    }
    if (t == List<_iurfgstf.CatalogComponent>) {
      return (data as List)
              .map((e) => deserialize<_iurfgstf.CatalogComponent>(e))
              .toList()
          as T;
    }
    if (t == List<_irz4gkx3.CatalogSource>) {
      return (data as List)
              .map((e) => deserialize<_irz4gkx3.CatalogSource>(e))
              .toList()
          as T;
    }
    if (t == List<_istvt7fh.CatalogGuide>) {
      return (data as List)
              .map((e) => deserialize<_istvt7fh.CatalogGuide>(e))
              .toList()
          as T;
    }
    if (t == List<_i7txxcnl.InspectionCapture>) {
      return (data as List)
              .map((e) => deserialize<_i7txxcnl.InspectionCapture>(e))
              .toList()
          as T;
    }
    if (t == List<_iw0ht0ul.InspectionTurn>) {
      return (data as List)
              .map((e) => deserialize<_iw0ht0ul.InspectionTurn>(e))
              .toList()
          as T;
    }
    if (t == List<_idiqdnd5.InspectionEvidence>) {
      return (data as List)
              .map((e) => deserialize<_idiqdnd5.InspectionEvidence>(e))
              .toList()
          as T;
    }
    if (t == List<_isytsei7.InspectionMeasurement>) {
      return (data as List)
              .map((e) => deserialize<_isytsei7.InspectionMeasurement>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_i0hf1cok.ProductLot>) {
      return (data as List)
              .map((e) => deserialize<_i0hf1cok.ProductLot>(e))
              .toList()
          as T;
    }
    if (t == List<_io2s7vu4.ScanEvidence>) {
      return (data as List)
              .map((e) => deserialize<_io2s7vu4.ScanEvidence>(e))
              .toList()
          as T;
    }
    if (t == List<_i1s0ba0e.LotExpiryEntry>) {
      return (data as List)
              .map((e) => deserialize<_i1s0ba0e.LotExpiryEntry>(e))
              .toList()
          as T;
    }
    if (t == List<_isypbpqw.DateCandidate>) {
      return (data as List)
              .map((e) => deserialize<_isypbpqw.DateCandidate>(e))
              .toList()
          as T;
    }
    if (t == List<_i890xzye.VisualMatch>) {
      return (data as List)
              .map((e) => deserialize<_i890xzye.VisualMatch>(e))
              .toList()
          as T;
    }
    if (t == List<_ijzi94vn.InspectionEntry>) {
      return (data as List)
              .map((e) => deserialize<_ijzi94vn.InspectionEntry>(e))
              .toList()
          as T;
    }
    if (t == List<int>) {
      return (data as List).map((e) => deserialize<int>(e)).toList() as T;
    }
    if (t == List<_iwyp36nw.MotionStanding>) {
      return (data as List)
              .map((e) => deserialize<_iwyp36nw.MotionStanding>(e))
              .toList()
          as T;
    }
    if (t == List<_i8fnj3lu.PackageObservation>) {
      return (data as List)
              .map((e) => deserialize<_i8fnj3lu.PackageObservation>(e))
              .toList()
          as T;
    }
    if (t == List<_idmr1u5f.WorkspaceSummary>) {
      return (data as List)
              .map((e) => deserialize<_idmr1u5f.WorkspaceSummary>(e))
              .toList()
          as T;
    }
    final modules = deserializationMetadata.modulesForDeserialization(
      t,
      className: rawDataClassName,
    );
    for (final module in modules) {
      try {
        return module.deserialize<T>(data, t);
      } on _isc.DeserializationTypeNotFoundException catch (_) {}
    }

    return super.deserialize<T>(data, t);
  }

  static String? getClassNameForType(Type type) {
    return switch (type) {
      _iedvxlxo.AccessRequest => 'AccessRequest',
      _i0y425vo.AssistFailure => 'AssistFailure',
      _i26x095g.ProviderConnections => 'ProviderConnections',
      _iq6t0htb.VisualMatch => 'VisualMatch',
      _izw8z7ou.Greeting => 'Greeting',
      _iurfgstf.CatalogComponent => 'CatalogComponent',
      _istvt7fh.CatalogGuide => 'CatalogGuide',
      _it0iish0.CatalogReference => 'CatalogReference',
      _ikjqikef.CatalogRelation => 'CatalogRelation',
      _irz4gkx3.CatalogSource => 'CatalogSource',
      _imu5qudt.CatalogStep => 'CatalogStep',
      _ifrbrqle.InspectionAnswer => 'InspectionAnswer',
      _i7txxcnl.InspectionCapture => 'InspectionCapture',
      _im0ml471.InspectionCatalog => 'InspectionCatalog',
      _i3nc6a1o.InspectionContent => 'InspectionContent',
      _i5k6x29e.InspectionEntry => 'InspectionEntry',
      _idiqdnd5.InspectionEvidence => 'InspectionEvidence',
      _ir2nyh8r.InspectionFailure => 'InspectionFailure',
      _iach56b3.InspectionMatch => 'InspectionMatch',
      _isytsei7.InspectionMeasurement => 'InspectionMeasurement',
      _iw0ht0ul.InspectionTurn => 'InspectionTurn',
      _ijagob8n.MotionChallenge => 'MotionChallenge',
      _i2dfe1yp.MotionRejected => 'MotionRejected',
      _iijshpzi.MotionRun => 'MotionRun',
      _ifw3khwt.MotionStanding => 'MotionStanding',
      _isor8b8y.ReconstructionFailure => 'ReconstructionFailure',
      _izqa0ebx.ReconstructionJob => 'ReconstructionJob',
      _iapimher.EquipmentRecord => 'EquipmentRecord',
      _i0hf1cok.ProductLot => 'ProductLot',
      _io2s7vu4.ScanEvidence => 'ScanEvidence',
      _ifrtf0xw.ScanFailure => 'ScanFailure',
      _i94g6k52.ScanProduct => 'ScanProduct',
      _igq7rj3r.ScanResolution => 'ScanResolution',
      _iprmmzzi.LotExpiryAnswer => 'LotExpiryAnswer',
      _i1s0ba0e.LotExpiryEntry => 'LotExpiryEntry',
      _isypbpqw.DateCandidate => 'DateCandidate',
      _iknng8jy.PackageObservation => 'PackageObservation',
      _izu1j8fh.Workspace => 'Workspace',
      _i70pj6je.WorkspaceEvent => 'WorkspaceEvent',
      _izkarupd.WorkspaceFailure => 'WorkspaceFailure',
      _iry9igce.WorkspaceInviteCode => 'WorkspaceInviteCode',
      _ik8kt5z4.WorkspaceSummary => 'WorkspaceSummary',
      _ => null,
    };
  }

  @override
  String? getClassNameForObject(Object? data) {
    String? className = super.getClassNameForObject(data);
    if (className != null) return className;

    if (data is Map<String, dynamic> && data['__className__'] is String) {
      return (data['__className__'] as String).replaceFirst('axiom.', '');
    }

    switch (data) {
      case _iedvxlxo.AccessRequest():
        return 'AccessRequest';
      case _i0y425vo.AssistFailure():
        return 'AssistFailure';
      case _i26x095g.ProviderConnections():
        return 'ProviderConnections';
      case _iq6t0htb.VisualMatch():
        return 'VisualMatch';
      case _izw8z7ou.Greeting():
        return 'Greeting';
      case _iurfgstf.CatalogComponent():
        return 'CatalogComponent';
      case _istvt7fh.CatalogGuide():
        return 'CatalogGuide';
      case _it0iish0.CatalogReference():
        return 'CatalogReference';
      case _ikjqikef.CatalogRelation():
        return 'CatalogRelation';
      case _irz4gkx3.CatalogSource():
        return 'CatalogSource';
      case _imu5qudt.CatalogStep():
        return 'CatalogStep';
      case _ifrbrqle.InspectionAnswer():
        return 'InspectionAnswer';
      case _i7txxcnl.InspectionCapture():
        return 'InspectionCapture';
      case _im0ml471.InspectionCatalog():
        return 'InspectionCatalog';
      case _i3nc6a1o.InspectionContent():
        return 'InspectionContent';
      case _i5k6x29e.InspectionEntry():
        return 'InspectionEntry';
      case _idiqdnd5.InspectionEvidence():
        return 'InspectionEvidence';
      case _ir2nyh8r.InspectionFailure():
        return 'InspectionFailure';
      case _iach56b3.InspectionMatch():
        return 'InspectionMatch';
      case _isytsei7.InspectionMeasurement():
        return 'InspectionMeasurement';
      case _iw0ht0ul.InspectionTurn():
        return 'InspectionTurn';
      case _ijagob8n.MotionChallenge():
        return 'MotionChallenge';
      case _i2dfe1yp.MotionRejected():
        return 'MotionRejected';
      case _iijshpzi.MotionRun():
        return 'MotionRun';
      case _ifw3khwt.MotionStanding():
        return 'MotionStanding';
      case _isor8b8y.ReconstructionFailure():
        return 'ReconstructionFailure';
      case _izqa0ebx.ReconstructionJob():
        return 'ReconstructionJob';
      case _iapimher.EquipmentRecord():
        return 'EquipmentRecord';
      case _i0hf1cok.ProductLot():
        return 'ProductLot';
      case _io2s7vu4.ScanEvidence():
        return 'ScanEvidence';
      case _ifrtf0xw.ScanFailure():
        return 'ScanFailure';
      case _i94g6k52.ScanProduct():
        return 'ScanProduct';
      case _igq7rj3r.ScanResolution():
        return 'ScanResolution';
      case _iprmmzzi.LotExpiryAnswer():
        return 'LotExpiryAnswer';
      case _i1s0ba0e.LotExpiryEntry():
        return 'LotExpiryEntry';
      case _isypbpqw.DateCandidate():
        return 'DateCandidate';
      case _iknng8jy.PackageObservation():
        return 'PackageObservation';
      case _izu1j8fh.Workspace():
        return 'Workspace';
      case _i70pj6je.WorkspaceEvent():
        return 'WorkspaceEvent';
      case _izkarupd.WorkspaceFailure():
        return 'WorkspaceFailure';
      case _iry9igce.WorkspaceInviteCode():
        return 'WorkspaceInviteCode';
      case _ik8kt5z4.WorkspaceSummary():
        return 'WorkspaceSummary';
    }
    className = _iaic.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_idp.$className';
    }
    className = _iacc.Protocol().getClassNameForObject(data);
    if (className != null) {
      return className.contains('.')
          ? className
          : 'serverpod_auth_core.$className';
    }
    return null;
  }

  @override
  dynamic deserializeByClassName(Map<String, dynamic> data) {
    var dataClassName = data['className'];
    if (dataClassName is! String) {
      return super.deserializeByClassName(data);
    }
    if (dataClassName == 'AccessRequest') {
      return deserialize<_iedvxlxo.AccessRequest>(data['data']);
    }
    if (dataClassName == 'AssistFailure') {
      return deserialize<_i0y425vo.AssistFailure>(data['data']);
    }
    if (dataClassName == 'ProviderConnections') {
      return deserialize<_i26x095g.ProviderConnections>(data['data']);
    }
    if (dataClassName == 'VisualMatch') {
      return deserialize<_iq6t0htb.VisualMatch>(data['data']);
    }
    if (dataClassName == 'Greeting') {
      return deserialize<_izw8z7ou.Greeting>(data['data']);
    }
    if (dataClassName == 'CatalogComponent') {
      return deserialize<_iurfgstf.CatalogComponent>(data['data']);
    }
    if (dataClassName == 'CatalogGuide') {
      return deserialize<_istvt7fh.CatalogGuide>(data['data']);
    }
    if (dataClassName == 'CatalogReference') {
      return deserialize<_it0iish0.CatalogReference>(data['data']);
    }
    if (dataClassName == 'CatalogRelation') {
      return deserialize<_ikjqikef.CatalogRelation>(data['data']);
    }
    if (dataClassName == 'CatalogSource') {
      return deserialize<_irz4gkx3.CatalogSource>(data['data']);
    }
    if (dataClassName == 'CatalogStep') {
      return deserialize<_imu5qudt.CatalogStep>(data['data']);
    }
    if (dataClassName == 'InspectionAnswer') {
      return deserialize<_ifrbrqle.InspectionAnswer>(data['data']);
    }
    if (dataClassName == 'InspectionCapture') {
      return deserialize<_i7txxcnl.InspectionCapture>(data['data']);
    }
    if (dataClassName == 'InspectionCatalog') {
      return deserialize<_im0ml471.InspectionCatalog>(data['data']);
    }
    if (dataClassName == 'InspectionContent') {
      return deserialize<_i3nc6a1o.InspectionContent>(data['data']);
    }
    if (dataClassName == 'InspectionEntry') {
      return deserialize<_i5k6x29e.InspectionEntry>(data['data']);
    }
    if (dataClassName == 'InspectionEvidence') {
      return deserialize<_idiqdnd5.InspectionEvidence>(data['data']);
    }
    if (dataClassName == 'InspectionFailure') {
      return deserialize<_ir2nyh8r.InspectionFailure>(data['data']);
    }
    if (dataClassName == 'InspectionMatch') {
      return deserialize<_iach56b3.InspectionMatch>(data['data']);
    }
    if (dataClassName == 'InspectionMeasurement') {
      return deserialize<_isytsei7.InspectionMeasurement>(data['data']);
    }
    if (dataClassName == 'InspectionTurn') {
      return deserialize<_iw0ht0ul.InspectionTurn>(data['data']);
    }
    if (dataClassName == 'MotionChallenge') {
      return deserialize<_ijagob8n.MotionChallenge>(data['data']);
    }
    if (dataClassName == 'MotionRejected') {
      return deserialize<_i2dfe1yp.MotionRejected>(data['data']);
    }
    if (dataClassName == 'MotionRun') {
      return deserialize<_iijshpzi.MotionRun>(data['data']);
    }
    if (dataClassName == 'MotionStanding') {
      return deserialize<_ifw3khwt.MotionStanding>(data['data']);
    }
    if (dataClassName == 'ReconstructionFailure') {
      return deserialize<_isor8b8y.ReconstructionFailure>(data['data']);
    }
    if (dataClassName == 'ReconstructionJob') {
      return deserialize<_izqa0ebx.ReconstructionJob>(data['data']);
    }
    if (dataClassName == 'EquipmentRecord') {
      return deserialize<_iapimher.EquipmentRecord>(data['data']);
    }
    if (dataClassName == 'ProductLot') {
      return deserialize<_i0hf1cok.ProductLot>(data['data']);
    }
    if (dataClassName == 'ScanEvidence') {
      return deserialize<_io2s7vu4.ScanEvidence>(data['data']);
    }
    if (dataClassName == 'ScanFailure') {
      return deserialize<_ifrtf0xw.ScanFailure>(data['data']);
    }
    if (dataClassName == 'ScanProduct') {
      return deserialize<_i94g6k52.ScanProduct>(data['data']);
    }
    if (dataClassName == 'ScanResolution') {
      return deserialize<_igq7rj3r.ScanResolution>(data['data']);
    }
    if (dataClassName == 'LotExpiryAnswer') {
      return deserialize<_iprmmzzi.LotExpiryAnswer>(data['data']);
    }
    if (dataClassName == 'LotExpiryEntry') {
      return deserialize<_i1s0ba0e.LotExpiryEntry>(data['data']);
    }
    if (dataClassName == 'DateCandidate') {
      return deserialize<_isypbpqw.DateCandidate>(data['data']);
    }
    if (dataClassName == 'PackageObservation') {
      return deserialize<_iknng8jy.PackageObservation>(data['data']);
    }
    if (dataClassName == 'Workspace') {
      return deserialize<_izu1j8fh.Workspace>(data['data']);
    }
    if (dataClassName == 'WorkspaceEvent') {
      return deserialize<_i70pj6je.WorkspaceEvent>(data['data']);
    }
    if (dataClassName == 'WorkspaceFailure') {
      return deserialize<_izkarupd.WorkspaceFailure>(data['data']);
    }
    if (dataClassName == 'WorkspaceInviteCode') {
      return deserialize<_iry9igce.WorkspaceInviteCode>(data['data']);
    }
    if (dataClassName == 'WorkspaceSummary') {
      return deserialize<_ik8kt5z4.WorkspaceSummary>(data['data']);
    }
    if (dataClassName.startsWith('serverpod_auth_idp.')) {
      return _iaic.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(19),
      });
    }
    if (dataClassName.startsWith('serverpod_auth_core.')) {
      return _iacc.Protocol().deserializeByClassName({
        ...data,
        'className': dataClassName.substring(20),
      });
    }
    return super.deserializeByClassName(data);
  }

  void _registerHostProtocols() {
    _iaic.Protocol().registerHostProtocol('axiom', this);
    _iacc.Protocol().registerHostProtocol('axiom', this);
  }

  @override
  String getModuleName() => 'axiom';

  /// Maps any `Record`s known to this [Protocol] to their JSON representation
  ///
  /// Throws in case the record type is not known.
  ///
  /// This method will return `null` (only) for `null` inputs.
  Map<String, dynamic>? mapRecordToJson(Record? record) {
    if (record == null) {
      return null;
    }
    try {
      return _iaic.Protocol().mapRecordToJson(record);
    } catch (_) {}
    try {
      return _iacc.Protocol().mapRecordToJson(record);
    } catch (_) {}
    throw Exception('Unsupported record type ${record.runtimeType}');
  }
}
