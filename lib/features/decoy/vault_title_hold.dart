/// How long the title is held to reach the vault from Mask Mode's decoy, and to
/// hide it again from inside. Kept apart from the two widgets that use it so
/// neither has to import the other (the reveal trigger imports the shell).
const Duration kVaultTitleHoldDuration = Duration(seconds: 2);
