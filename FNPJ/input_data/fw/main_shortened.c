#include <stdint.h>

#define SRAM_TEST_ADDR0 0x00010400U
#define SRAM_TEST_ADDR1 0x00010404U

#define UART_TX (*(volatile uint32_t *)0x10000000U)

#define SHA_BASE 0x20000000U
#define SHA_CTRL_STAT (*(volatile uint32_t *)(SHA_BASE + 0x00U))
#define SHA_DATA_WORD (*(volatile uint32_t *)(SHA_BASE + 0x04U))
#define SHA_HASH(i) (*(volatile uint32_t *)(SHA_BASE + 0x20U + ((uint32_t)(i) << 2)))

#define TIMER_BASE 0x20000100U
#define TIMER_CTRL (*(volatile uint32_t *)(TIMER_BASE + 0x00U))
#define TIMER_CMP (*(volatile uint32_t *)(TIMER_BASE + 0x04U))
#define TIMER_CNT (*(volatile uint32_t *)(TIMER_BASE + 0x08U))
#define TIMER_STATUS (*(volatile uint32_t *)(TIMER_BASE + 0x0CU))

#define GPIO_BASE 0x20000200U
#define GPIO_OUT (*(volatile uint32_t *)(GPIO_BASE + 0x00U))
#define GPIO_OE (*(volatile uint32_t *)(GPIO_BASE + 0x04U))
#define GPIO_IN (*(volatile uint32_t *)(GPIO_BASE + 0x08U))

static const char MSG_T1[] = "toi_yeu_uit";
static const char MSG_T2[] = "tanprodz";
static const char MSG_T3[] = "thacomobihome";
static const char MSG_T6[] = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq";

static const uint32_t EXP_T1[8] = {
    0x920c567aU, 0xf0b7856fU, 0x601b3b9bU, 0x5e31fd8dU,
    0xfbf4c865U, 0x8514d672U, 0x818b5e10U, 0xdc7ea28bU};
static const uint32_t EXP_T2[8] = {
    0x1c241145U, 0xf61fecc7U, 0xe5fb3d28U, 0x11558e68U,
    0xb589548aU, 0x671f5ad6U, 0xd8b19b49U, 0x7539648bU};
static const uint32_t EXP_T3[8] = {
    0xaf7b2255U, 0x6046c054U, 0xaeaf26c2U, 0x43188cbeU,
    0x9723544cU, 0xf03ccc7aU, 0x79916cb9U, 0xc56b01d3U};
static const uint32_t EXP_T4[8] = {
    0x41edece4U, 0x2d63e8d9U, 0xbf515a9bU, 0xa6932e1cU,
    0x20cbc9f5U, 0xa5d13464U, 0x5adb5db1U, 0xb9737ea3U};
static const uint32_t EXP_T5[8] = {
    0xe3b0c442U, 0x98fc1c14U, 0x9afbf4c8U, 0x996fb924U,
    0x27ae41e4U, 0x649b934cU, 0xa495991bU, 0x7852b855U};
static const uint32_t EXP_T6[8] = {
    0x248d6a61U, 0xd20638b8U, 0xe5c02693U, 0x0c3e6039U,
    0xa33ce459U, 0x64ff2167U, 0xf6ecedd4U, 0x19db06c1U};

static const char HEX[] = "0123456789abcdef";

static void uart_putc(char c)
{
    UART_TX = (uint32_t)(uint8_t)c;
}

static void uart_puts(const char *s)
{
    while (*s)
        uart_putc(*s++);
}

static void uart_puthex8(uint8_t v)
{
    uart_putc(HEX[(v >> 4) & 0x0FU]);
    uart_putc(HEX[v & 0x0FU]);
}

static int test_sram(void)
{
    volatile uint32_t *w0 = (volatile uint32_t *)SRAM_TEST_ADDR0;
    volatile uint8_t *b1 = (volatile uint8_t *)(SRAM_TEST_ADDR0 + 1U);
    volatile uint32_t *w1 = (volatile uint32_t *)SRAM_TEST_ADDR1;

    *w0 = 0x12345678U;
    if (*w0 != 0x12345678U)
        return 0;

    *b1 = 0xABU;
    if (*w0 != 0x1234AB78U)
        return 0;

    *w1 = 0xCAFEBABEU;
    return (*w1 == 0xCAFEBABEU);
}

static int test_timer(void)
{
    /* One-shot */
    TIMER_CTRL = 0x00U;
    TIMER_STATUS = 0x01U;
    TIMER_CNT = 0x00U;
    TIMER_CMP = 200U;
    TIMER_CTRL = 0x01U;

    uint32_t mid = TIMER_CNT;
    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }
    if (mid == 0U || mid >= 200U || TIMER_CTRL != 0U || TIMER_CNT != 0U)
        return 0;

    TIMER_STATUS = 0x01U;
    if (TIMER_STATUS != 0U)
        return 0;

    /* Auto-reload (2 lan tran lien tiep) */
    TIMER_CNT = 0x00U;
    TIMER_CMP = 100U;
    TIMER_CTRL = 0x03U;

    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }
    TIMER_STATUS = 0x01U;
    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }

    int ok = (TIMER_CTRL == 3U);
    TIMER_CTRL = 0x00U;
    TIMER_STATUS = 0x01U;
    return ok;
}

static int test_gpio(uint8_t *in_out)
{
    GPIO_OE = 0xF0U;
    GPIO_OUT = 0x5AU;
    if ((GPIO_OE & 0xFFU) != 0xF0U || (GPIO_OUT & 0xFFU) != 0x5AU)
        return 0;

    GPIO_OE = 0xFFU;
    GPIO_OUT = 0xA5U;
    if ((GPIO_OE & 0xFFU) != 0xFFU || (GPIO_OUT & 0xFFU) != 0xA5U)
        return 0;

    *in_out = (uint8_t)(GPIO_IN & 0xFFU);
    return (*in_out == 0x3CU);
}

static void sha_wait_ready(void)
{
    while ((SHA_CTRL_STAT & 0x01U) == 0U)
    {
    }
}

static int sha_finish_check(const uint32_t exp[8])
{
    sha_wait_ready();
    SHA_CTRL_STAT = 0x02U;
    while ((SHA_CTRL_STAT & 0x02U) != 0U)
    {
    }
    while ((SHA_CTRL_STAT & 0x02U) == 0U)
    {
    }

    for (uint32_t j = 0; j < 8U; j++)
    {
        if (SHA_HASH(j) != exp[j])
            return 0;
    }
    return 1;
}

static int sha_run_bytes(const uint8_t *msg, uint32_t len, const uint32_t exp[8])
{
    SHA_CTRL_STAT = 0x01U;
    sha_wait_ready();

    uint32_t i = 0;
    while (i + 4U <= len)
    {
        uint32_t w = ((uint32_t)msg[i] << 24) |
                     ((uint32_t)msg[i + 1] << 16) |
                     ((uint32_t)msg[i + 2] << 8) |
                     ((uint32_t)msg[i + 3]);
        sha_wait_ready();
        SHA_DATA_WORD = w;
        i += 4U;
    }
    uint32_t rem = len - i;
    for (uint32_t k = 0; k < rem; k++)
    {
        volatile uint8_t *p = (volatile uint8_t *)(SHA_BASE + 0x04U + (3U - k));
        sha_wait_ready();
        *p = msg[i + k];
    }
    return sha_finish_check(exp);
}

static int sha_run_repeat(uint32_t word_be, uint32_t count, const uint32_t exp[8])
{
    SHA_CTRL_STAT = 0x01U;
    sha_wait_ready();
    for (uint32_t i = 0; i < count; i++)
    {
        sha_wait_ready();
        SHA_DATA_WORD = word_be;
    }
    return sha_finish_check(exp);
}

int main(void)
{
    int ok = 1, r;
    uint8_t in_val = 0;

    r = test_sram();
    if (!r)
        ok = 0;
    uart_puts(r ? "RAM:OK\n" : "RAM:FL\n");

    r = test_timer();
    if (!r)
        ok = 0;
    uart_puts(r ? "TMR:OK\n" : "TMR:FL\n");

    r = test_gpio(&in_val);
    if (!r)
        ok = 0;
    uart_puts(r ? "GPIO:OK(" : "GPIO:FL(");
    uart_puthex8(in_val);
    uart_puts(")\n");

    uart_puts("SHA:");
    r = sha_run_bytes((const uint8_t *)MSG_T1, 11U, EXP_T1);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    r = sha_run_bytes((const uint8_t *)MSG_T2, 8U, EXP_T2);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    r = sha_run_bytes((const uint8_t *)MSG_T3, 13U, EXP_T3);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    r = sha_run_repeat(0x61616161U, 250U, EXP_T4);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    r = sha_run_bytes((const uint8_t *)0, 0U, EXP_T5);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    r = sha_run_bytes((const uint8_t *)MSG_T6, 56U, EXP_T6);
    if (!r)
        ok = 0;
    uart_putc(r ? 'P' : 'F');
    uart_putc('\n');

    if (ok)
    {
        uart_puts("ALL PASS\n");
        GPIO_OUT = 0xAAU;
    }
    else
    {
        uart_puts("FAIL\n");
        GPIO_OUT = 0xEEU;
    }
    return 0;
}