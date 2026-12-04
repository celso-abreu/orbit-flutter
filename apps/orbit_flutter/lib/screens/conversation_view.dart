import 'package:flutter/material.dart';

import '../models/conversation.dart';
import '../orbit_apple_tokens.dart';
import '../orbit_icons.dart';
import '../widgets/orbit_loading_indicator.dart';

class ConversationView extends StatelessWidget {
  const ConversationView(
      {super.key, required this.conversation, required this.generatingTurnId});

  final Conversation conversation;
  final String? generatingTurnId;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
            itemCount: conversation.turns.length,
            itemBuilder: (context, index) {
              final turn = conversation.turns[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 26),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 18, vertical: 14),
                          decoration: BoxDecoration(
                            color: OrbitAppleTokens.homeSurface,
                            borderRadius: BorderRadius.circular(20),
                            border:
                                Border.all(color: OrbitAppleTokens.homeOutline),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                turn.prompt.isEmpty
                                    ? 'Analise os arquivos anexados.'
                                    : turn.prompt,
                                style: OrbitAppleTokens.body,
                              ),
                              if (turn.attachments.isNotEmpty) ...[
                                const SizedBox(height: 9),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 6,
                                  children: turn.attachments
                                      .map((name) => Chip(
                                            visualDensity:
                                                VisualDensity.compact,
                                            avatar: const Icon(
                                                OrbitIcons.attachment,
                                                size: 15),
                                            label: Text(name,
                                                overflow:
                                                    TextOverflow.ellipsis),
                                          ))
                                      .toList(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 2, right: 12),
                          child: ExcludeSemantics(
                            child: Icon(
                              Icons.blur_circular,
                              size: 22,
                              color: OrbitAppleTokens.accent,
                            ),
                          ),
                        ),
                        Expanded(
                          child: turn.response.isEmpty &&
                                  turn.id == generatingTurnId
                              ? const Padding(
                                  padding: EdgeInsets.only(top: 5),
                                  child: OrbitLoadingIndicator(size: 16),
                                )
                              : SelectableText(
                                  turn.response.isEmpty
                                      ? 'Resposta interrompida.'
                                      : turn.response,
                                  style: OrbitAppleTokens.body
                                      .copyWith(height: 1.5),
                                ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      );
}
