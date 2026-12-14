/*ECE 8903: FPGA Design and Verification*/
/*Initialize the DMA Driver, set up S2MM and MM2S*/
#include "dma_driver.h"
#include "xaxidma.h"
#include "xaxidma_hw.h"
#include "xparameters.h"
#include "xstatus.h"
#include "sleep.h"

#define DMA_BASEADDR 0x40400000U
#define DMA_TIMEOUT  100000U

static XAxiDma dma;

int dma_init(void)
{
    XAxiDma_Config *config;
    int status;

#ifdef SDT
    config = XAxiDma_LookupConfig(DMA_BASEADDR);
#else
    config = XAxiDma_LookupConfig(XPAR_AXIDMA_0_DEVICE_ID);
#endif

    if (config == NULL)
    {
        return XST_FAILURE;
    }

    status = XAxiDma_CfgInitialize(&dma, config);
    if (status != XST_SUCCESS)
    {
        return XST_FAILURE;
    }

    if (XAxiDma_HasSg(&dma))
    {
        return XST_FAILURE;
    }

    //Disable the Interrupts (Polling)
    XAxiDma_IntrDisable(&dma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DMA_TO_DEVICE);
    XAxiDma_IntrDisable(&dma, XAXIDMA_IRQ_ALL_MASK, XAXIDMA_DEVICE_TO_DMA);
    
    return XST_SUCCESS;
}

int dma_receive(u32 *buffer, u32 length)
{
    return XAxiDma_SimpleTransfer(&dma, (UINTPTR)buffer, length, XAXIDMA_DEVICE_TO_DMA);
}

int dma_transmit(const u32 *buffer, u32 length)
{
    return XAxiDma_SimpleTransfer(&dma, (UINTPTR)buffer, length, XAXIDMA_DMA_TO_DEVICE);
}

int dma_wait(void)
{
    u32 timeout = DMA_TIMEOUT;
    u32 tx_status;
    u32 rx_status;

    while (timeout > 0)
    {
        tx_status = XAxiDma_ReadReg(DMA_BASEADDR, XAXIDMA_TX_OFFSET + XAXIDMA_SR_OFFSET);
        rx_status = XAxiDma_ReadReg(DMA_BASEADDR, XAXIDMA_RX_OFFSET + XAXIDMA_SR_OFFSET);

        if ((tx_status | rx_status) & XAXIDMA_ERR_ALL_MASK)
        {
            return XST_FAILURE;
        }

        if (!XAxiDma_Busy(&dma, XAXIDMA_DMA_TO_DEVICE) && !XAxiDma_Busy(&dma, XAXIDMA_DEVICE_TO_DMA))
        {
            return XST_SUCCESS;
        }

        timeout--;
        usleep(1);
    }
    return XST_FAILURE;
}
