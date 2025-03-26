// types of calibration
const String linearCal = "Linear";
const String dynamicCal = "Dinâmica";
const String polyCal = "Polinomial";
const String movingAverageCal = "Média Movel";

// const List<String> calibrationTypes = [linearCal, dynamicCal, polyCal, movingAverageCal]

// Default calibration experiments types
const List<String> calibrationDefaultTypes = [
  "Média Movel",
  "Adicionar equação linear",
  "Adicionar equação dinâmica",
];

// dynamic warning
const String dynamicWarning =
    "Para calibrar corretamente, registre a entrada "
    "no momento exato da aplicação no circuito. Adicione apenas pontos "
    "confiáveis e gere a equação após coletar todos os dados necessários.";

const String movingAverageWarning =
    "Não é necessário salvar dados para aplicar a Média Móvel. Use diretamente "
    "na leitura do sensor.";
