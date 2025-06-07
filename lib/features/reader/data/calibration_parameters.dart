class CalibrationParameters {
  double gain = 1;
  double bias = 0;
  double tau = 0;
  int windowLength = 1;
  double input = 0;
  double inputTime = 0;

  partialUpdate({
    double? newGain,
    double? newBias,
    double? newTau,
    int? newWindowLength,
    double? newInput,
    double? newInputTime,
  }) {
    if (newGain != null) {
      gain = newGain;
    }
    if (newBias != null) {
      bias = newBias;
    }
    if (newTau != null) {
      tau = newTau;
    }
    if (newWindowLength != null) {
      windowLength = newWindowLength;
    }
    if (newInput != null) {
      input = newInput;
    }
    if (newInputTime != null) {
      inputTime = newInputTime;
    }
  }

  completeUpdate(
    double newGain,
    double newBias,
    double newTau,
    int newWindowLength,
  ) {
    gain = newGain;
    bias = newBias;
    tau = newTau;
    windowLength = newWindowLength;
  }
}
