// ATTENDANCE COMPONENTS: Reusable UI Widgets

import 'package:flutter/material.dart';

import '../../../theme/app_theme.dart';

class AttendanceBottomAction extends StatelessWidget {
  final bool isConfirmed;
  final bool isEditingSaved;
  final bool isLoading;

  final VoidCallback onEnableEditing;
  final VoidCallback onDiscard;
  final Future<bool> Function() onPreview;
  final VoidCallback onSave;

  const AttendanceBottomAction({
    super.key,
    required this.isConfirmed,
    required this.isEditingSaved,
    required this.isLoading,
    required this.onEnableEditing,
    required this.onDiscard,
    required this.onPreview,
    required this.onSave,
  });

  Future<void> _handlePreview() async {
    await onPreview();
  }

  @override
  Widget build(BuildContext context) {
    if (isConfirmed && !isEditingSaved) {
      return _buildConfirmedActions();
    }

    return _buildEditableActions();
  }

  Widget _buildConfirmedActions() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.green.withValues(alpha: 0.07),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.green.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Attendance Confirmed',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'This attendance record has been saved and locked.',
            style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
          ),
          const SizedBox(height: 14),
          OutlinedButton.icon(
            onPressed: isLoading ? null : onEnableEditing,
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Edit Saved Attendance'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              side: BorderSide(color: AppTheme.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableActions() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (isEditingSaved) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.edit_note, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Editing previously saved attendance',
                      style: TextStyle(
                        color: Colors.deepOrange,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          OutlinedButton.icon(
            onPressed: isLoading ? null : _handlePreview,
            icon: const Icon(Icons.preview_outlined),
            label: const Text('Preview Attendance'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 13),
              side: BorderSide(color: AppTheme.primary),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: isLoading ? null : onSave,
            icon: isLoading
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: Text(
              isLoading
                  ? 'Saving Attendance...'
                  : isEditingSaved
                  ? 'Update Attendance'
                  : 'Save Attendance',
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: isLoading ? null : onDiscard,
            icon: const Icon(Icons.refresh),
            label: const Text('Discard Changes'),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
          ),
        ],
      ),
    );
  }
}

// Next file connection: File 1 parent screen is connected to this component through AttendanceBottomAction and its callbacks.
