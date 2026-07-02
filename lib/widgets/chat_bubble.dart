import 'package:flutter/material.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../models/chat_message.dart';
import '../theme/app_theme.dart';
import 'user_avatar.dart';
import '../models/app_user.dart';

class ChatBubble extends StatelessWidget {
  final ChatMessage message;
  final VoidCallback? onReply;

  const ChatBubble({super.key, required this.message, this.onReply});

  @override
  Widget build(BuildContext context) {
    final isMe = message.isMe;
    final isTeacher = message.userRole == 'teacher';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        mainAxisAlignment:
            isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
        children: [
          if (!isMe) ...[
            UserAvatar(
              user: AppUser(
                id: message.userId,
                username: message.username,
                role: message.userRole,
                createdAt: DateTime.now(),
              ),
              size: 36,
              showOnline: false,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: GestureDetector(
              onLongPress: onReply,
              child: Column(
                crossAxisAlignment:
                    isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(left: 4, right: 4, bottom: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          isMe ? 'Вы' : message.username,
                          style: TextStyle(
                            color: isMe 
                                ? AppColors.purple.withOpacity(0.8) 
                                : (isTeacher ? AppColors.amber : AppColors.textSecondary),
                            fontWeight: FontWeight.w700,
                            fontSize: 11,
                          ),
                        ),
                        if (isTeacher && !isMe) ...[
                          const SizedBox(width: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.amber.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                  color: AppColors.amber.withOpacity(0.4)),
                            ),
                            child: const Text(
                              '🎓 Учитель',
                              style: TextStyle(
                                  color: AppColors.amber, fontSize: 10),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (message.replyTo != null)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.purple.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                        border: const Border(
                          left: BorderSide(
                              color: AppColors.purple, width: 3),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            message.replyToUsername ?? '',
                            style: const TextStyle(
                              color: AppColors.purple,
                              fontWeight: FontWeight.w700,
                              fontSize: 11,
                            ),
                          ),
                          Text(
                            message.replyToMessage ?? '',
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 12,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  Container(
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.72,
                    ),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: isMe
                          ? AppColors.purple
                          : isTeacher
                              ? AppColors.amber.withOpacity(0.12)
                              : AppColors.surfaceLight,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(18),
                        topRight: const Radius.circular(18),
                        bottomLeft: Radius.circular(isMe ? 18 : 4),
                        bottomRight: Radius.circular(isMe ? 4 : 18),
                      ),
                      border: isTeacher && !isMe
                          ? Border.all(
                              color: AppColors.amber.withOpacity(0.3))
                          : null,
                    ),
                    child: Text(
                      message.message,
                      style: TextStyle(
                        color: isMe ? Colors.white : AppColors.textPrimary,
                        fontSize: 14,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    timeago.format(message.createdAt, locale: 'ru'),
                    style: const TextStyle(
                      color: AppColors.textMuted,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isMe) const SizedBox(width: 8),
        ],
      ),
    );
  }
}
