# Mapeamento Direto em FPGA — Arty A7-35T

Implementação em **Verilog HDL** de um sistema de **Mapeamento Direto**, desenvolvido a partir dos conceitos estudados na disciplina de **Organização e Arquitetura de Computadores I (OAC1)**.

O projeto foi desenvolvido utilizando **Xilinx Vivado** e possui duas versões: uma destinada à validação por simulação e outra adaptada para execução e validação em uma **FPGA Arty A7-35T**.

---

## Sobre o projeto

O objetivo deste projeto é implementar e validar, em hardware, o conceito de **Mapeamento Direto**, utilizando uma FPGA para executar a lógica descrita em Verilog.

O desenvolvimento foi realizado em duas etapas:

- **Mapeamento Direto:** implementação utilizada para testes e validação por simulação.
- **Mapeamento Direto com LED:** implementação adaptada para execução na FPGA Arty A7-35T, utilizando os LEDs da placa para visualizar o funcionamento do circuito.

A versão com LED foi utilizada para a **validação em hardware físico**.

---

## Tecnologias utilizadas

- Verilog HDL
- Xilinx Vivado
- FPGA Arty A7-35T
- Sistemas Digitais


---

## Estrutura do projeto

Os arquivos Verilog principais utilizados para executar o projeto estão localizados no diretório:

```text
src/src/
