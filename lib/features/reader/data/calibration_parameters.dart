class CalibrationParameters {
  double gain = 1;
  double bias = 0;
  double tau = 0;
  int windowLength = 1;

  partialUpdate({
    double? newGain,
    double? newBias,
    double? newTau,
    int? newWindowLength,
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
