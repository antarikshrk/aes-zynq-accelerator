/*ECE 8903: FPGA Design and Verification*/
/*Communicate with the UART Registers of the Zynq, send Data to/from*/

#include "uart_driver.h"
#include "xparameters.h"
#include "xuartps.h"
#include "xuartps_hw.h"
#include "xstatus.h"

#define UART_BAUD_RATE 115200

static XUartPs uart; //Static for maintenance 
volatile u32 uart_fail = 0; //1 = LookupConfig Null, 2 = CfgInitialize, 3 = SetDataFormat
volatile int uart_status = 0;
volatile u32 uart_probe = 0;


int uart_init(void)
{
    if (XUartPs_LookupConfig(0xE0000000U) != NULL) uart_probe |= 1;   /* PS UART0 */
    if (XUartPs_LookupConfig(0xE0001000U) != NULL) uart_probe |= 2;   /* PS UART1 */
    XUartPs_Config *config;
    int status;

#ifdef SDT
    config = XUartPs_LookupConfig(0xE0001000U);
#else
    config = XUartPs_LookupConfig(XPAR_XUARTPS_0_DEVICE_ID);
#endif
    if (config == NULL) //Return Failure if not configured
    {
        uart_fail = 1;
        return XST_FAILURE;
    }

    status = XUartPs_CfgInitialize(&uart, config, config->BaseAddress); //Initialize Peripheral and Driver Instance
    if (status != XST_SUCCESS)
    {
        uart_fail = 2;
        uart_status = status;
        return XST_FAILURE;
    }

    XUartPsFormat format = {
        .BaudRate = UART_BAUD_RATE,
        .DataBits = XUARTPS_FORMAT_8_BITS,
        .Parity = XUARTPS_FORMAT_NO_PARITY,
        .StopBits = XUARTPS_FORMAT_1_STOP_BIT
    };

    status = XUartPs_SetDataFormat(&uart, &format); // Configure the Baud Rate, Data Bits, Parity, and Stop
    if (status != XST_SUCCESS)
    {
        uart_fail = 3;
        uart_status = status;
        return XST_FAILURE;
    }

    XUartPs_SetOperMode(&uart, XUARTPS_OPER_MODE_NORMAL); // Select normal operation
    return XST_SUCCESS; // If returned, successfully initialized
}

u8 uart_get_byte(void) //Receive FIFO RX Data and Read a Byte
{
    return XUartPs_RecvByte(uart.Config.BaseAddress);
}

int uart_read_line(char *buffer, unsigned int capacity) //Buffer = Destination Array, Capacity = Total Length
{
    unsigned int index = 0; //Index to point to buffer character
    int overflow = 0; //Once overflow or the Index extends, stop
    u8 data;

    if (buffer == NULL || capacity == 0)
    {
        return -1; //If Empty, Stop
    }

    while (1)
    {
        data = uart_get_byte();
        if (data == '\r') //Start of Line
        { 
            continue;
        }

        if (data == '\n') //Newline
        {
            break;
        }

        if (index < capacity -1) //Reserve space for null terminator
        {
            buffer[index] = (char)data;
            index++;
        }
        else
        {
            overflow = 1;
        }
    }
    buffer[index] = '\0';
    if (overflow)
    {
        return -1;
    }

    return (int)index; //Num of Characters Received
}

void uart_send_bytes(const u8 *data, u32 length) //Write a Byte to the FIFO
{
    for (u32 i = 0; i < length; i++)
    {
        XUartPs_SendByte(uart.Config.BaseAddress, data[i]);
    }
}

