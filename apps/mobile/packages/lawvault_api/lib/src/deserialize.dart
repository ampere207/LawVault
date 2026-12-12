import 'package:lawvault_api/src/model/add_case_member_request.dart';
import 'package:lawvault_api/src/model/alert.dart';
import 'package:lawvault_api/src/model/alert_ack.dart';
import 'package:lawvault_api/src/model/alert_list.dart';
import 'package:lawvault_api/src/model/alert_list_counts.dart';
import 'package:lawvault_api/src/model/alert_rules_run.dart';
import 'package:lawvault_api/src/model/alert_rules_run_result.dart';
import 'package:lawvault_api/src/model/alert_rules_run_result_reconcile.dart';
import 'package:lawvault_api/src/model/alert_subject.dart';
import 'package:lawvault_api/src/model/analysis_job.dart';
import 'package:lawvault_api/src/model/analysis_run.dart';
import 'package:lawvault_api/src/model/anchor.dart';
import 'package:lawvault_api/src/model/anchor_leaf_fields.dart';
import 'package:lawvault_api/src/model/anchor_leaf_kinds.dart';
import 'package:lawvault_api/src/model/anchor_list.dart';
import 'package:lawvault_api/src/model/anchor_ots.dart';
import 'package:lawvault_api/src/model/anchor_run.dart';
import 'package:lawvault_api/src/model/anomaly.dart';
import 'package:lawvault_api/src/model/anomaly_evidence.dart';
import 'package:lawvault_api/src/model/anomaly_list.dart';
import 'package:lawvault_api/src/model/anomaly_list_counts.dart';
import 'package:lawvault_api/src/model/anomaly_review.dart';
import 'package:lawvault_api/src/model/approval.dart';
import 'package:lawvault_api/src/model/approval_can.dart';
import 'package:lawvault_api/src/model/approval_decisions_inner.dart';
import 'package:lawvault_api/src/model/approval_evidence.dart';
import 'package:lawvault_api/src/model/approval_list.dart';
import 'package:lawvault_api/src/model/approval_policy.dart';
import 'package:lawvault_api/src/model/approval_policy_list.dart';
import 'package:lawvault_api/src/model/approval_result.dart';
import 'package:lawvault_api/src/model/ask_copilot.dart';
import 'package:lawvault_api/src/model/audit_batch.dart';
import 'package:lawvault_api/src/model/audit_batch_list.dart';
import 'package:lawvault_api/src/model/audit_batch_report.dart';
import 'package:lawvault_api/src/model/audit_batch_report_chain.dart';
import 'package:lawvault_api/src/model/audit_batch_report_ledger.dart';
import 'package:lawvault_api/src/model/audit_batch_run.dart';
import 'package:lawvault_api/src/model/audit_chain_report.dart';
import 'package:lawvault_api/src/model/audit_event.dart';
import 'package:lawvault_api/src/model/audit_page.dart';
import 'package:lawvault_api/src/model/auth_user.dart';
import 'package:lawvault_api/src/model/capture_created.dart';
import 'package:lawvault_api/src/model/capture_manifest.dart';
import 'package:lawvault_api/src/model/capture_manifest_captured_at.dart';
import 'package:lawvault_api/src/model/capture_manifest_file.dart';
import 'package:lawvault_api/src/model/capture_manifest_location.dart';
import 'package:lawvault_api/src/model/capture_manifest_location_any_of.dart';
import 'package:lawvault_api/src/model/capture_manifest_location_any_of1.dart';
import 'package:lawvault_api/src/model/capture_status.dart';
import 'package:lawvault_api/src/model/capture_status_tsa.dart';
import 'package:lawvault_api/src/model/case_detail.dart';
import 'package:lawvault_api/src/model/case_detail_can.dart';
import 'package:lawvault_api/src/model/case_graph.dart';
import 'package:lawvault_api/src/model/case_list.dart';
import 'package:lawvault_api/src/model/case_map.dart';
import 'package:lawvault_api/src/model/case_map_no_location_inner.dart';
import 'package:lawvault_api/src/model/case_member.dart';
import 'package:lawvault_api/src/model/case_member_candidate_list.dart';
import 'package:lawvault_api/src/model/case_member_candidate_list_items_inner.dart';
import 'package:lawvault_api/src/model/case_member_list.dart';
import 'package:lawvault_api/src/model/case_summary.dart';
import 'package:lawvault_api/src/model/chain_step.dart';
import 'package:lawvault_api/src/model/chain_step_via.dart';
import 'package:lawvault_api/src/model/complete_task_request.dart';
import 'package:lawvault_api/src/model/compliance_report.dart';
import 'package:lawvault_api/src/model/compliance_report_summary.dart';
import 'package:lawvault_api/src/model/compliance_result.dart';
import 'package:lawvault_api/src/model/compliance_result_findings_inner.dart';
import 'package:lawvault_api/src/model/copilot_action.dart';
import 'package:lawvault_api/src/model/copilot_action_one_of.dart';
import 'package:lawvault_api/src/model/copilot_action_one_of1.dart';
import 'package:lawvault_api/src/model/copilot_action_one_of2.dart';
import 'package:lawvault_api/src/model/copilot_answer.dart';
import 'package:lawvault_api/src/model/copilot_citation.dart';
import 'package:lawvault_api/src/model/copilot_message.dart';
import 'package:lawvault_api/src/model/copilot_segment.dart';
import 'package:lawvault_api/src/model/copilot_session.dart';
import 'package:lawvault_api/src/model/copilot_stream_event.dart';
import 'package:lawvault_api/src/model/copilot_stream_event_one_of.dart';
import 'package:lawvault_api/src/model/copilot_stream_event_one_of1.dart';
import 'package:lawvault_api/src/model/copilot_stream_event_one_of2.dart';
import 'package:lawvault_api/src/model/correlation_item.dart';
import 'package:lawvault_api/src/model/correlation_list.dart';
import 'package:lawvault_api/src/model/correlation_list_counts.dart';
import 'package:lawvault_api/src/model/correlation_reason.dart';
import 'package:lawvault_api/src/model/correlation_rescore.dart';
import 'package:lawvault_api/src/model/correlation_review.dart';
import 'package:lawvault_api/src/model/correlation_suggestion.dart';
import 'package:lawvault_api/src/model/create_approval_request.dart';
import 'package:lawvault_api/src/model/create_capture_request.dart';
import 'package:lawvault_api/src/model/create_case_request.dart';
import 'package:lawvault_api/src/model/create_copilot_session.dart';
import 'package:lawvault_api/src/model/create_dossier_request.dart';
import 'package:lawvault_api/src/model/create_task_request.dart';
import 'package:lawvault_api/src/model/create_upload_request.dart';
import 'package:lawvault_api/src/model/create_user_request.dart';
import 'package:lawvault_api/src/model/custody_event.dart';
import 'package:lawvault_api/src/model/custody_inbox.dart';
import 'package:lawvault_api/src/model/custody_inbox_item.dart';
import 'package:lawvault_api/src/model/custody_inbox_item_pending.dart';
import 'package:lawvault_api/src/model/custody_result.dart';
import 'package:lawvault_api/src/model/custody_timeline.dart';
import 'package:lawvault_api/src/model/custody_timeline_approvals.dart';
import 'package:lawvault_api/src/model/custody_timeline_approvals_transfers_inner.dart';
import 'package:lawvault_api/src/model/custody_timeline_can.dart';
import 'package:lawvault_api/src/model/custody_timeline_pending.dart';
import 'package:lawvault_api/src/model/decide_approval_request.dart';
import 'package:lawvault_api/src/model/derivative.dart';
import 'package:lawvault_api/src/model/device.dart';
import 'package:lawvault_api/src/model/device_list.dart';
import 'package:lawvault_api/src/model/dossier.dart';
import 'package:lawvault_api/src/model/dossier_list.dart';
import 'package:lawvault_api/src/model/dossier_manifest.dart';
import 'package:lawvault_api/src/model/dossier_manifest_file.dart';
import 'package:lawvault_api/src/model/dossier_manifest_file_signature.dart';
import 'package:lawvault_api/src/model/dossier_manifest_items_inner.dart';
import 'package:lawvault_api/src/model/dossier_manifest_items_inner_anchor.dart';
import 'package:lawvault_api/src/model/dossier_manifest_tsa.dart';
import 'package:lawvault_api/src/model/dossier_manifest_warnings_inner.dart';
import 'package:lawvault_api/src/model/dossier_tsa.dart';
import 'package:lawvault_api/src/model/enroll_code.dart';
import 'package:lawvault_api/src/model/enroll_code_request.dart';
import 'package:lawvault_api/src/model/enrollable_users.dart';
import 'package:lawvault_api/src/model/enrollable_users_items_inner.dart';
import 'package:lawvault_api/src/model/event_chain.dart';
import 'package:lawvault_api/src/model/evidence_analysis.dart';
import 'package:lawvault_api/src/model/evidence_detail.dart';
import 'package:lawvault_api/src/model/evidence_detail_can.dart';
import 'package:lawvault_api/src/model/evidence_detail_metadata.dart';
import 'package:lawvault_api/src/model/evidence_detail_metadata_content_type.dart';
import 'package:lawvault_api/src/model/evidence_detail_metadata_location.dart';
import 'package:lawvault_api/src/model/evidence_list.dart';
import 'package:lawvault_api/src/model/evidence_summary.dart';
import 'package:lawvault_api/src/model/extracted_content.dart';
import 'package:lawvault_api/src/model/graph_edge.dart';
import 'package:lawvault_api/src/model/graph_node.dart';
import 'package:lawvault_api/src/model/initiate_transfer_request.dart';
import 'package:lawvault_api/src/model/insider_run.dart';
import 'package:lawvault_api/src/model/insider_run_result.dart';
import 'package:lawvault_api/src/model/integrity_check.dart';
import 'package:lawvault_api/src/model/ledger_status.dart';
import 'package:lawvault_api/src/model/legal_hit.dart';
import 'package:lawvault_api/src/model/legal_hit_source.dart';
import 'package:lawvault_api/src/model/legal_mapping.dart';
import 'package:lawvault_api/src/model/legal_mapping_from.dart';
import 'package:lawvault_api/src/model/legal_mapping_source.dart';
import 'package:lawvault_api/src/model/legal_mapping_targets_inner.dart';
import 'package:lawvault_api/src/model/legal_ref.dart';
import 'package:lawvault_api/src/model/legal_search_result.dart';
import 'package:lawvault_api/src/model/legal_section.dart';
import 'package:lawvault_api/src/model/legal_section_maps_from_inner.dart';
import 'package:lawvault_api/src/model/legal_section_parts_inner.dart';
import 'package:lawvault_api/src/model/legal_source.dart';
import 'package:lawvault_api/src/model/legal_source_list.dart';
import 'package:lawvault_api/src/model/legal_suggest_request.dart';
import 'package:lawvault_api/src/model/legal_suggestion.dart';
import 'package:lawvault_api/src/model/login_request.dart';
import 'package:lawvault_api/src/model/login_response.dart';
import 'package:lawvault_api/src/model/malware_review_request.dart';
import 'package:lawvault_api/src/model/malware_scan.dart';
import 'package:lawvault_api/src/model/malware_scan_review.dart';
import 'package:lawvault_api/src/model/map_conflict.dart';
import 'package:lawvault_api/src/model/map_point.dart';
import 'package:lawvault_api/src/model/merkle_step.dart';
import 'package:lawvault_api/src/model/mfa_enroll_request.dart';
import 'package:lawvault_api/src/model/mfa_enroll_response.dart';
import 'package:lawvault_api/src/model/mfa_verify_request.dart';
import 'package:lawvault_api/src/model/person_ref.dart';
import 'package:lawvault_api/src/model/problem.dart';
import 'package:lawvault_api/src/model/public_anchor_proof.dart';
import 'package:lawvault_api/src/model/public_dossier_verification.dart';
import 'package:lawvault_api/src/model/public_dossier_verification_ledger.dart';
import 'package:lawvault_api/src/model/public_keys.dart';
import 'package:lawvault_api/src/model/public_keys_keys_inner.dart';
import 'package:lawvault_api/src/model/public_verification.dart';
import 'package:lawvault_api/src/model/public_verification_last_integrity_check.dart';
import 'package:lawvault_api/src/model/public_verification_ledger.dart';
import 'package:lawvault_api/src/model/qr_issue.dart';
import 'package:lawvault_api/src/model/queued_ledger_op.dart';
import 'package:lawvault_api/src/model/reason_request.dart';
import 'package:lawvault_api/src/model/recovery.dart';
import 'package:lawvault_api/src/model/recovery_decision.dart';
import 'package:lawvault_api/src/model/recovery_request_body.dart';
import 'package:lawvault_api/src/model/refresh_request.dart';
import 'package:lawvault_api/src/model/register_device_request.dart';
import 'package:lawvault_api/src/model/reject_transfer_request.dart';
import 'package:lawvault_api/src/model/resilience_dashboard.dart';
import 'package:lawvault_api/src/model/resilience_dashboard_grid_inner.dart';
import 'package:lawvault_api/src/model/resilience_dashboard_intervals.dart';
import 'package:lawvault_api/src/model/resilience_scan.dart';
import 'package:lawvault_api/src/model/respond_transfer_request.dart';
import 'package:lawvault_api/src/model/revoke_sessions_response.dart';
import 'package:lawvault_api/src/model/save_sec63_request.dart';
import 'package:lawvault_api/src/model/scan_request.dart';
import 'package:lawvault_api/src/model/sec63_certificate.dart';
import 'package:lawvault_api/src/model/sec63_certificate_context_inner.dart';
import 'package:lawvault_api/src/model/sec63_certificate_history_inner.dart';
import 'package:lawvault_api/src/model/sec63_certificate_template.dart';
import 'package:lawvault_api/src/model/sec63_field.dart';
import 'package:lawvault_api/src/model/sec63_field_suggested.dart';
import 'package:lawvault_api/src/model/sec63_values.dart';
import 'package:lawvault_api/src/model/sec63_version.dart';
import 'package:lawvault_api/src/model/storage_copy.dart';
import 'package:lawvault_api/src/model/stored_copy.dart';
import 'package:lawvault_api/src/model/task.dart';
import 'package:lawvault_api/src/model/task_can.dart';
import 'package:lawvault_api/src/model/task_list.dart';
import 'package:lawvault_api/src/model/time_claim.dart';
import 'package:lawvault_api/src/model/token_response.dart';
import 'package:lawvault_api/src/model/tsa_check.dart';
import 'package:lawvault_api/src/model/update_approval_policy_request.dart';
import 'package:lawvault_api/src/model/update_case_request.dart';
import 'package:lawvault_api/src/model/update_task_request.dart';
import 'package:lawvault_api/src/model/update_user_request.dart';
import 'package:lawvault_api/src/model/upload_session.dart';
import 'package:lawvault_api/src/model/user_list.dart';
import 'package:lawvault_api/src/model/user_summary.dart';
import 'package:lawvault_api/src/model/verify_evidence_response.dart';

final _regList = RegExp(r'^List<(.*)>$');
final _regSet = RegExp(r'^Set<(.*)>$');
final _regMap = RegExp(r'^Map<String,(.*)>$');

ReturnType deserialize<ReturnType, BaseType>(
  dynamic value,
  String targetType, {
  bool growable = true,
}) {
  switch (targetType) {
    case 'String':
      return '$value' as ReturnType;
    case 'int':
      return (value is int ? value : int.parse('$value')) as ReturnType;
    case 'bool':
      if (value is bool) {
        return value as ReturnType;
      }
      final valueString = '$value'.toLowerCase();
      return (valueString == 'true' || valueString == '1') as ReturnType;
    case 'double':
      return (value is double ? value : double.parse('$value')) as ReturnType;
    case 'AddCaseMemberRequest':
      return AddCaseMemberRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Alert':
      return Alert.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AlertAck':
      return AlertAck.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AlertKind':
    case 'AlertList':
      return AlertList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AlertListCounts':
      return AlertListCounts.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AlertRulesRun':
      return AlertRulesRun.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AlertRulesRunResult':
      return AlertRulesRunResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AlertRulesRunResultReconcile':
      return AlertRulesRunResultReconcile.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'AlertSeverity':
    case 'AlertSubject':
      return AlertSubject.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisJob':
      return AnalysisJob.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisRun':
      return AnalysisRun.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnalysisStatus':
    case 'Anchor':
      return Anchor.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnchorLeafFields':
      return AnchorLeafFields.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnchorLeafKinds':
      return AnchorLeafKinds.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnchorList':
      return AnchorList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnchorNetwork':
    case 'AnchorOts':
      return AnchorOts.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnchorRun':
      return AnchorRun.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnchorStatus':
    case 'Anomaly':
      return Anomaly.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnomalyEvidence':
      return AnomalyEvidence.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnomalyKind':
    case 'AnomalyList':
      return AnomalyList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AnomalyListCounts':
      return AnomalyListCounts.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnomalyReview':
      return AnomalyReview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AnomalyStatus':
    case 'Approval':
      return Approval.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ApprovalCan':
      return ApprovalCan.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ApprovalDecisionsInner':
      return ApprovalDecisionsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalEvidence':
      return ApprovalEvidence.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalKind':
    case 'ApprovalList':
      return ApprovalList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ApprovalNeed':
    case 'ApprovalPolicy':
      return ApprovalPolicy.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalPolicyList':
      return ApprovalPolicyList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalResult':
      return ApprovalResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ApprovalStatus':
    case 'AskCopilot':
      return AskCopilot.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditBatch':
      return AuditBatch.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditBatchList':
      return AuditBatchList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditBatchReport':
      return AuditBatchReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditBatchReportChain':
      return AuditBatchReportChain.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditBatchReportLedger':
      return AuditBatchReportLedger.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditBatchRun':
      return AuditBatchRun.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditChainReport':
      return AuditChainReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'AuditEvent':
      return AuditEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuditPage':
      return AuditPage.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'AuthUser':
      return AuthUser.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaptureCreated':
      return CaptureCreated.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureManifest':
      return CaptureManifest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureManifestCapturedAt':
      return CaptureManifestCapturedAt.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureManifestFile':
      return CaptureManifestFile.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureManifestLocation':
      return CaptureManifestLocation.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureManifestLocationAnyOf':
      return CaptureManifestLocationAnyOf.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CaptureManifestLocationAnyOf1':
      return CaptureManifestLocationAnyOf1.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CaptureStatus':
      return CaptureStatus.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaptureStatusTsa':
      return CaptureStatusTsa.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaseDetail':
      return CaseDetail.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaseDetailCan':
      return CaseDetailCan.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaseGraph':
      return CaseGraph.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaseList':
      return CaseList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaseMap':
      return CaseMap.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaseMapNoLocationInner':
      return CaseMapNoLocationInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaseMember':
      return CaseMember.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CaseMemberCandidateList':
      return CaseMemberCandidateList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaseMemberCandidateListItemsInner':
      return CaseMemberCandidateListItemsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CaseMemberList':
      return CaseMemberList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CaseRole':
    case 'CaseStatus':
    case 'CaseSummary':
      return CaseSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ChainStep':
      return ChainStep.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'ChainStepVia':
      return ChainStepVia.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CompleteTaskRequest':
      return CompleteTaskRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ComplianceReport':
      return ComplianceReport.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ComplianceReportSummary':
      return ComplianceReportSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ComplianceResult':
      return ComplianceResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ComplianceResultFindingsInner':
      return ComplianceResultFindingsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CopilotAction':
      return CopilotAction.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotActionOneOf':
      return CopilotActionOneOf.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotActionOneOf1':
      return CopilotActionOneOf1.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotActionOneOf2':
      return CopilotActionOneOf2.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotAnswer':
      return CopilotAnswer.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotCitation':
      return CopilotCitation.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotIntent':
    case 'CopilotMessage':
      return CopilotMessage.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotSegment':
      return CopilotSegment.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotSession':
      return CopilotSession.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotStreamEvent':
      return CopilotStreamEvent.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotStreamEventOneOf':
      return CopilotStreamEventOneOf.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotStreamEventOneOf1':
      return CopilotStreamEventOneOf1.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotStreamEventOneOf2':
      return CopilotStreamEventOneOf2.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CopilotTruth':
    case 'CopyState':
    case 'CorrelationItem':
      return CorrelationItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationList':
      return CorrelationList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationListCounts':
      return CorrelationListCounts.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationQueue':
    case 'CorrelationReason':
      return CorrelationReason.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationRelation':
    case 'CorrelationRescore':
      return CorrelationRescore.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationReview':
      return CorrelationReview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CorrelationSuggestion':
      return CorrelationSuggestion.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateApprovalRequest':
      return CreateApprovalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateCaptureRequest':
      return CreateCaptureRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateCaseRequest':
      return CreateCaseRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateCopilotSession':
      return CreateCopilotSession.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateDossierRequest':
      return CreateDossierRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateTaskRequest':
      return CreateTaskRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateUploadRequest':
      return CreateUploadRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CreateUserRequest':
      return CreateUserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyEvent':
      return CustodyEvent.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CustodyInbox':
      return CustodyInbox.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'CustodyInboxItem':
      return CustodyInboxItem.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyInboxItemPending':
      return CustodyInboxItemPending.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyResult':
      return CustodyResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyTimeline':
      return CustodyTimeline.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyTimelineApprovals':
      return CustodyTimelineApprovals.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyTimelineApprovalsTransfersInner':
      return CustodyTimelineApprovalsTransfersInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'CustodyTimelineCan':
      return CustodyTimelineCan.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'CustodyTimelinePending':
      return CustodyTimelinePending.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DecideApprovalRequest':
      return DecideApprovalRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Derivative':
      return Derivative.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Device':
      return Device.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeviceList':
      return DeviceList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DeviceStatus':
    case 'Dossier':
      return Dossier.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DossierList':
      return DossierList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'DossierManifest':
      return DossierManifest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DossierManifestFile':
      return DossierManifestFile.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DossierManifestFileSignature':
      return DossierManifestFileSignature.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DossierManifestItemsInner':
      return DossierManifestItemsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DossierManifestItemsInnerAnchor':
      return DossierManifestItemsInnerAnchor.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DossierManifestTsa':
      return DossierManifestTsa.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'DossierManifestWarningsInner':
      return DossierManifestWarningsInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'DossierStatus':
    case 'DossierTsa':
      return DossierTsa.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EnrollCode':
      return EnrollCode.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EnrollCodeRequest':
      return EnrollCodeRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EnrollableUsers':
      return EnrollableUsers.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EnrollableUsersItemsInner':
      return EnrollableUsersItemsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EventChain':
      return EventChain.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EvidenceAnalysis':
      return EvidenceAnalysis.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EvidenceDetail':
      return EvidenceDetail.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EvidenceDetailCan':
      return EvidenceDetailCan.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EvidenceDetailMetadata':
      return EvidenceDetailMetadata.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'EvidenceDetailMetadataContentType':
      return EvidenceDetailMetadataContentType.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EvidenceDetailMetadataLocation':
      return EvidenceDetailMetadataLocation.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'EvidenceList':
      return EvidenceList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'EvidenceSource':
    case 'EvidenceStatus':
    case 'EvidenceSummary':
      return EvidenceSummary.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExtractedContent':
      return ExtractedContent.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ExtractedKind':
    case 'GraphEdge':
      return GraphEdge.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'GraphNode':
      return GraphNode.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'GraphProvenance':
    case 'InitiateTransferRequest':
      return InitiateTransferRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'InsiderRun':
      return InsiderRun.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'InsiderRunResult':
      return InsiderRunResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IntegrityCheck':
      return IntegrityCheck.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'IntegrityState':
    case 'KeySecurityLevel':
    case 'LedgerStatus':
      return LedgerStatus.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalHit':
      return LegalHit.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalHitSource':
      return LegalHitSource.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalMapping':
      return LegalMapping.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalMappingFrom':
      return LegalMappingFrom.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalMappingSource':
      return LegalMappingSource.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalMappingTargetsInner':
      return LegalMappingTargetsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalRef':
      return LegalRef.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalSearchResult':
      return LegalSearchResult.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalSection':
      return LegalSection.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalSectionMapsFromInner':
      return LegalSectionMapsFromInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalSectionPartsInner':
      return LegalSectionPartsInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalSource':
      return LegalSource.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LegalSourceList':
      return LegalSourceList.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalSuggestRequest':
      return LegalSuggestRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LegalSuggestion':
      return LegalSuggestion.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'LocationSource':
    case 'LoginRequest':
      return LoginRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'LoginResponse':
      return LoginResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MalwareReviewRequest':
      return MalwareReviewRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MalwareScan':
      return MalwareScan.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MalwareScanReview':
      return MalwareScanReview.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MapConflict':
      return MapConflict.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MapPoint':
      return MapPoint.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MediaType':
    case 'MerkleStep':
      return MerkleStep.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'MfaEnrollRequest':
      return MfaEnrollRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MfaEnrollResponse':
      return MfaEnrollResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'MfaVerifyRequest':
      return MfaVerifyRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'OrgCode':
    case 'PersonRef':
      return PersonRef.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Problem':
      return Problem.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PublicAnchorProof':
      return PublicAnchorProof.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PublicDossierVerification':
      return PublicDossierVerification.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PublicDossierVerificationLedger':
      return PublicDossierVerificationLedger.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PublicKeys':
      return PublicKeys.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'PublicKeysKeysInner':
      return PublicKeysKeysInner.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PublicVerification':
      return PublicVerification.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'PublicVerificationLastIntegrityCheck':
      return PublicVerificationLastIntegrityCheck.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'PublicVerificationLedger':
      return PublicVerificationLedger.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'QrIssue':
      return QrIssue.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'QueuedLedgerOp':
      return QueuedLedgerOp.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ReasonRequest':
      return ReasonRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Recovery':
      return Recovery.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'RecoveryDecision':
      return RecoveryDecision.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecoveryRequestBody':
      return RecoveryRequestBody.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RecoveryStatus':
    case 'RefreshRequest':
      return RefreshRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RegisterDeviceRequest':
      return RegisterDeviceRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RejectTransferRequest':
      return RejectTransferRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ResilienceDashboard':
      return ResilienceDashboard.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ResilienceDashboardGridInner':
      return ResilienceDashboardGridInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ResilienceDashboardIntervals':
      return ResilienceDashboardIntervals.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'ResilienceScan':
      return ResilienceScan.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RespondTransferRequest':
      return RespondTransferRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'RevokeSessionsResponse':
      return RevokeSessionsResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Role':
    case 'SaveSec63Request':
      return SaveSec63Request.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'ScanRequest':
      return ScanRequest.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Sec63Certificate':
      return Sec63Certificate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Sec63CertificateContextInner':
      return Sec63CertificateContextInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Sec63CertificateHistoryInner':
      return Sec63CertificateHistoryInner.fromJson(
            value as Map<String, dynamic>,
          )
          as ReturnType;
    case 'Sec63CertificateTemplate':
      return Sec63CertificateTemplate.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Sec63Field':
      return Sec63Field.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Sec63FieldSuggested':
      return Sec63FieldSuggested.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'Sec63Part':
    case 'Sec63Status':
    case 'Sec63Values':
      return Sec63Values.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Sec63Version':
      return Sec63Version.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'Sensitivity':
    case 'StorageCopy':
      return StorageCopy.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'StoredCopy':
      return StoredCopy.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'SuggestionStatus':
    case 'Task':
      return Task.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TaskCan':
      return TaskCan.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TaskKind':
    case 'TaskList':
      return TaskList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TaskStatus':
    case 'TimeClaim':
      return TimeClaim.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'TimeSource':
    case 'TokenResponse':
      return TokenResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'TsaCheck':
      return TsaCheck.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UpdateApprovalPolicyRequest':
      return UpdateApprovalPolicyRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateCaseRequest':
      return UpdateCaseRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateTaskRequest':
      return UpdateTaskRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UpdateUserRequest':
      return UpdateUserRequest.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UploadSession':
      return UploadSession.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    case 'UploadState':
    case 'UserList':
      return UserList.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'UserStatus':
    case 'UserSummary':
      return UserSummary.fromJson(value as Map<String, dynamic>) as ReturnType;
    case 'VerifyEvidenceResponse':
      return VerifyEvidenceResponse.fromJson(value as Map<String, dynamic>)
          as ReturnType;
    default:
      RegExpMatch? match;

      if (value is List && (match = _regList.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toList(growable: growable)
            as ReturnType;
      }
      if (value is Set && (match = _regSet.firstMatch(targetType)) != null) {
        targetType = match![1]!; // ignore: parameter_assignments
        return value
                .map<BaseType>(
                  (dynamic v) => deserialize<BaseType, BaseType>(
                    v,
                    targetType,
                    growable: growable,
                  ),
                )
                .toSet()
            as ReturnType;
      }
      if (value is Map && (match = _regMap.firstMatch(targetType)) != null) {
        targetType = match![1]!.trim(); // ignore: parameter_assignments
        return Map<String, BaseType>.fromIterables(
              value.keys as Iterable<String>,
              value.values.map(
                (dynamic v) => deserialize<BaseType, BaseType>(
                  v,
                  targetType,
                  growable: growable,
                ),
              ),
            )
            as ReturnType;
      }
      break;
  }
  throw Exception('Cannot deserialize');
}
