import 'package:desktop_drop/desktop_drop.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import 'package:file_crypto/controllers/app_settings_controller.dart';
import 'package:file_crypto/controllers/crypto_controller.dart';
import 'package:file_crypto/core/crypto/crypto_exceptions.dart';
import 'package:file_crypto/l10n/app_localizations.dart';
import 'package:file_crypto/models/crypto_batch_result.dart';
import 'package:file_crypto/models/crypto_mode.dart';
import 'package:file_crypto/theme/app_theme.dart';
import 'package:file_crypto/ui/widgets/drag_overlay.dart';
import 'package:file_crypto/ui/widgets/empty_drop_zone.dart';
import 'package:file_crypto/ui/widgets/file_item_card.dart';
import 'package:file_crypto/ui/widgets/file_summary_bar.dart';
import 'package:file_crypto/ui/widgets/password_dialog.dart';
import 'package:file_crypto/ui/widgets/progress_dialog.dart';
import 'package:file_crypto/ui/widgets/result_dialog.dart';
import 'package:file_crypto/ui/widgets/workspace_header.dart';

class CryptoWorkspace extends StatefulWidget {
  final CryptoController controller;
  final AppSettingsController settings;

  const CryptoWorkspace({
    super.key,
    required this.controller,
    required this.settings,
  });

  @override
  State<CryptoWorkspace> createState() => _CryptoWorkspaceState();
}

class _CryptoWorkspaceState extends State<CryptoWorkspace> {
  bool _isDragging = false;

  CryptoMode get _mode => widget.controller.mode;

  Future<void> _pickFiles() async {
    final result = await FilePicker.platform.pickFiles(allowMultiple: true);
    if (result == null) return;

    final paths = result.files.map((f) => f.path).whereType<String>();
    final summary = await widget.controller.addFilePaths(paths);
    if (!mounted) return;
    _notifySkippedFolders(summary.skippedDirectoryCount);
  }

  Future<void> _handleDrop(DropDoneDetails details) async {
    setState(() => _isDragging = false);
    if (details.files.isEmpty) return;

    final paths = details.files.map((f) => f.path);
    final summary = await widget.controller.addFilePaths(paths);
    if (!mounted) return;
    _notifySkippedFolders(summary.skippedDirectoryCount);
  }

  void _notifySkippedFolders(int count) {
    if (count <= 0) return;
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(l10n.foldersSkipped(count))),
      );
  }

  void _removeFile(int index) {
    final removed = widget.controller.removeAt(index);
    if (removed == null || !mounted) return;

    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(l10n.fileRemoved(removed.name)),
          duration: const Duration(seconds: 3),
          action: SnackBarAction(
            label: l10n.undo,
            onPressed: () {
              widget.controller.insertAt(index, removed);
            },
          ),
        ),
      );
  }

  Future<void> _startCryptoFlow() async {
    final l10n = AppLocalizations.of(context);
    if (widget.controller.isEmpty) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text(l10n.pleaseAddFilesFirst)),
        );
      return;
    }

    final password = await PasswordDialog.show(
      context,
      mode: _mode,
      fileCount: widget.controller.fileCount,
    );
    if (password == null || password.isEmpty || !mounted) return;

    final totalFiles = widget.controller.fileCount;
    final fgTitle =
        _mode == CryptoMode.encrypt ? l10n.encryptTitle : l10n.decryptTitle;
    final fgText = l10n.foregroundProcessing;

    bool dialogOpen = true;
    // Show non-dismissible M3 progress dialog while processing in background Isolate.
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CryptoProgressDialog(
        mode: _mode,
        totalCount: totalFiles,
        progressListenable: widget.controller.progressNotifier,
      ),
    ).whenComplete(() {
      dialogOpen = false;
    });

    CryptoBatchResult? batchResult;
    CryptoException? preflightError;

    try {
      batchResult = await widget.controller.execute(
        password: password,
        foregroundTitle: fgTitle,
        foregroundText: fgText,
      );
    } on CryptoException catch (e) {
      preflightError = e;
    } finally {
      if (dialogOpen && mounted) {
        Navigator.of(context, rootNavigator: true).pop();
      }
    }

    if (!mounted) return;

    if (preflightError != null) {
      final message = preflightError is StoragePermissionCancelledException
          ? l10n.errorStorageCancelled
          : l10n.errorGeneric;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      return;
    }

    if (batchResult != null && batchResult.results.isNotEmpty) {
      await CryptoResultDialog.show(
        context,
        mode: _mode,
        result: batchResult,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final cryptoColors = context.cryptoColors;
    final accent = cryptoColors.accentFor(_mode);

    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final files = widget.controller.files;
        final hasFiles = files.isNotEmpty;

        return DropTarget(
          onDragEntered: (_) => setState(() => _isDragging = true),
          onDragExited: (_) => setState(() => _isDragging = false),
          onDragDone: _handleDrop,
          child: Stack(
            children: [
              Column(
                children: [
                  WorkspaceHeader(mode: _mode, settings: widget.settings),
                  if (hasFiles)
                    FileSummaryBar(
                      mode: _mode,
                      fileCount: files.length,
                      formattedTotalSize: widget.controller.formattedTotalSize,
                      nonEncryptedFileCount:
                          widget.controller.nonEncryptedFileCount,
                      onAddFiles: _pickFiles,
                      onClearAll: widget.controller.clearAll,
                    ),
                  Expanded(
                    child: hasFiles
                        ? ListView.builder(
                            padding: const EdgeInsets.fromLTRB(0, 4, 0, 108),
                            itemCount: files.length,
                            itemBuilder: (context, index) {
                              final item = files[index];
                              return FileItemCard(
                                item: item,
                                mode: _mode,
                                onRemove: () => _removeFile(index),
                              );
                            },
                          )
                        : EmptyDropZone(
                            mode: _mode,
                            onPickFiles: _pickFiles,
                          ),
                  ),
                ],
              ),
              Positioned(
                right: 20,
                bottom: 20,
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  transitionBuilder: (child, anim) => ScaleTransition(
                    scale: CurvedAnimation(parent: anim, curve: Curves.easeOut),
                    child: FadeTransition(opacity: anim, child: child),
                  ),
                  child: hasFiles
                      ? FloatingActionButton.extended(
                          key: ValueKey('fab_action_${_mode.name}'),
                          heroTag: 'fab_action_${_mode.name}',
                          onPressed: widget.controller.isProcessing
                              ? null
                              : _startCryptoFlow,
                          backgroundColor: accent,
                          foregroundColor: Colors.white,
                          icon: Icon(
                            _mode == CryptoMode.encrypt
                                ? Icons.lock_rounded
                                : Icons.lock_open_rounded,
                            size: 20,
                          ),
                          label: Text(
                            _mode == CryptoMode.encrypt
                                ? l10n.actionEncrypt
                                : l10n.actionDecrypt,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        )
                      : FloatingActionButton(
                          key: ValueKey('fab_add_${_mode.name}'),
                          heroTag: 'fab_add_${_mode.name}',
                          onPressed: _pickFiles,
                          backgroundColor: cryptoColors.containerFor(_mode),
                          foregroundColor: accent,
                          elevation: 1,
                          child: const Icon(Icons.add_rounded, size: 28),
                        ),
                ),
              ),
              if (_isDragging) DragOverlay(mode: _mode),
            ],
          ),
        );
      },
    );
  }
}
