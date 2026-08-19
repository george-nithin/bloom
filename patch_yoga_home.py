import re

with open("lib/features/yoga/act_yoga_home.dart", "r") as f:
    content = f.read()

# 1. Provide an image for the hero section if none exists
# Currently: 
# final hasImage = session.imageUrl.isNotEmpty || session.thumbnailUrl.isNotEmpty;
# final displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
new_image_logic = """
    final bool hasImage = true; // Always show an image
    String displayImage = session.imageUrl.isNotEmpty ? session.imageUrl : session.thumbnailUrl;
    if (displayImage.isEmpty) {
      // Provide a nice yoga fallback image based on the session name
      if (session.name.toLowerCase().contains('relax') || session.name.toLowerCase().contains('sleep')) {
        displayImage = "https://images.unsplash.com/photo-1544367567-0f2fcb009e0b?q=80&w=800&auto=format&fit=crop";
      } else if (session.name.toLowerCase().contains('flow') || session.name.toLowerCase().contains('morning')) {
        displayImage = "https://images.unsplash.com/photo-1599901860904-17e6ed7083a0?q=80&w=800&auto=format&fit=crop";
      } else {
        displayImage = "https://images.unsplash.com/photo-1518611012118-696072aa579a?q=80&w=800&auto=format&fit=crop";
      }
    }
"""
content = re.sub(
    r"final hasImage =.*?;[\s\n]*final displayImage =.*?;",
    new_image_logic.strip(),
    content,
    flags=re.MULTILINE | re.DOTALL
)


# 2. Fix the overflow in the Row with equipment
old_row = """                Row(
                  children: [
                    const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFFF4D79)),
                    const SizedBox(width: 4),
                    Text(
                      "$durationMinutes min",
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.signal_cellular_alt, size: 14, color: Color(0xFFFF4D79)),
                    const SizedBox(width: 4),
                    Text(
                      session.difficulty.isNotEmpty ? session.difficulty : "Beginner",
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(width: 12),
                    const Icon(Icons.fitness_center_outlined, size: 14, color: Color(0xFFFF4D79)),
                    const SizedBox(width: 4),
                    Text(
                      session.equipmentRequired ? session.equipment.join(", ") : "No Equipment",
                      style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                    ),
                  ],
                ),"""

new_row = """                Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.timer_outlined, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        Text(
                          "$durationMinutes min",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.signal_cellular_alt, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        Text(
                          session.difficulty.isNotEmpty ? session.difficulty : "Beginner",
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.fitness_center_outlined, size: 14, color: Color(0xFFFF4D79)),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            session.equipmentRequired ? session.equipment.join(", ") : "No Equipment",
                            style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),"""
content = content.replace(old_row, new_row)

with open("lib/features/yoga/act_yoga_home.dart", "w") as f:
    f.write(content)

