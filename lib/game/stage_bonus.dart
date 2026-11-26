/// One optional score boost per attempt. Wrong answers do not consume it.
class StageBonus {
  bool used = false;
  bool armed = false;
  int awarded = 0;
  void reset() {
    used = false;
    armed = false;
    awarded = 0;
  }

  bool activate() {
    if (used) return false;
    used = true;
    armed = true;
    return true;
  }

  int apply(int earned) {
    if (!armed || earned <= 0) return 0;
    armed = false;
    awarded += earned;
    return earned;
  }
}
