## Security Policy

### Scope

This repository contains reproducible Julia research code for market-regime analysis and risk metrics. It is not a production custody, execution, accounting, or investment-advice system.

### Reporting a vulnerability

Please do not open a public issue for a suspected security problem. Contact @thayroncarlessi through GitHub with a private description, reproduction steps, affected commit, and impact assessment. Do not include client data, credentials, tokens, or other secrets.

### Data and credentials

Never commit client information, market credentials, API tokens, private keys, OAuth files, local databases, or unredacted reports. Use synthetic fixtures for tests and examples.

### Model and operational risk

Every result should record data source, observation date, model version, parameters, regime rule, validation window, and limitations. No future observation may enter a label or forecast.
