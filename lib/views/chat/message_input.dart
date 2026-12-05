import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class MessageInput extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isEditing;
  final VoidCallback onSubmit;
  final VoidCallback onCancelEdit;

  const MessageInput({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isEditing,
    required this.onSubmit,
    required this.onCancelEdit,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Material(
      elevation: 8,
      color: scheme.surface,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isEditing)
              Container(
                color: scheme.secondaryContainer,
                padding: const EdgeInsets.only(left: 16, right: 4),
                child: Row(
                  children: [
                    Icon(
                      Icons.edit,
                      size: 18,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Editing message',
                        style: TextStyle(color: scheme.onSecondaryContainer),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Cancel editing',
                      icon: const Icon(Icons.close),
                      onPressed: onCancelEdit,
                    ),
                  ],
                ),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      minLines: 1,
                      maxLines: 5,
                      keyboardType: TextInputType.multiline,
                      textCapitalization: TextCapitalization.sentences,
                      inputFormatters: [LengthLimitingTextInputFormatter(2000)],
                      decoration: InputDecoration(
                        hintText:
                            isEditing ? 'Edit your message' : 'Type a message',
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: controller,
                    builder: (context, value, _) {
                      final canSubmit = value.text.trim().isNotEmpty;
                      return IconButton.filled(
                        tooltip: isEditing ? 'Save changes' : 'Send',
                        onPressed: canSubmit ? onSubmit : null,
                        icon: Icon(isEditing ? Icons.check : Icons.send),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}