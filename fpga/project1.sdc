## Временные ограничения для проекта project1
## Плата DE1, ПЛИС EP2C20F484C7.
## Тактовый вход C — кнопка KEY[3] (PIN_T21).
## Частота 50 МГц взята как расчётная для оценки быстродействия схемы.

create_clock -name C -period 20.000 [get_ports {C}]

derive_clock_uncertainty
