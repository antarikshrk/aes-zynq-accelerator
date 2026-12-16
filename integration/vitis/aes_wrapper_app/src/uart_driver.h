/*ECE 8903: FPGA Design and Verification*/
#ifndef UART_DRIVER_H
#define UART_DRIVER_H

#include "xil_types.h"

int uart_init(void); //Configure UART Peripheral
int uart_read_line(char *buffer, unsigned int capacity); //Receive a complete command from the Python
u8 uart_get_byte(void); //Receive 1 Byte
void uart_send_bytes(const u8 *data, u32 length); //Transmit the Key, Plaintext, Ciphertext

#endif