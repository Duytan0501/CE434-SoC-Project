#include <stdint.h>

/* =========================================================================
 * Memory Map (khop voi axi_decoder.v va top.v)
 * ========================================================================= */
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

/* =========================================================================
 * 6 Test Vectors SHA-256 (khop 100% voi sha256_top_tb.v)
 * ========================================================================= */
static const char MSG_T1[] = "toi_yeu_uit";                                              /* 11 bytes */
static const char MSG_T2[] = "tanprodz";                                                 /*  8 bytes */
static const char MSG_T3[] = "thacomobihome";                                            /* 13 bytes */
static const char MSG_T6[] = "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq"; /* 56 bytes */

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

static const char HEX_DIGITS[] = "0123456789abcdef";

/* =========================================================================
 * Ham in UART (khong dung phep nhan/chia - chuan RV32I)
 * ========================================================================= */
static void uart_putc(char c)
{
    UART_TX = (uint32_t)(uint8_t)c;
}

static void uart_puts(const char *s)
{
    while (*s)
    {
        uart_putc(*s++);
    }
}

static void uart_puthex8(uint8_t v)
{
    uart_putc(HEX_DIGITS[(v >> 4) & 0x0FU]);
    uart_putc(HEX_DIGITS[v & 0x0FU]);
}

static void uart_puthex32(uint32_t v)
{
    for (int shift = 28; shift >= 0; shift -= 4)
    {
        uart_putc(HEX_DIGITS[(v >> shift) & 0x0FU]);
    }
}

static void uart_putdec(uint32_t v)
{
    static const uint32_t pow10[10] = {
        1000000000U, 100000000U, 10000000U, 1000000U, 100000U,
        10000U, 1000U, 100U, 10U, 1U};
    int started = 0;
    for (int i = 0; i < 10; i++)
    {
        uint32_t d = 0;
        uint32_t p = pow10[i];
        while (v >= p)
        {
            v -= p;
            d++;
        }
        if (d != 0U || started || i == 9)
        {
            uart_putc((char)('0' + d));
            started = 1;
        }
    }
}

static void uart_puthash(const uint32_t h[8])
{
    for (int i = 0; i < 8; i++)
    {
        uart_puthex32(h[i]);
    }
}

/* =========================================================================
 * 1. TEST SRAM (32-bit word R/W + 8-bit RMW + o nho thu 2)
 * ========================================================================= */
static int test_sram(void)
{
    volatile uint32_t *w0 = (volatile uint32_t *)SRAM_TEST_ADDR0;
    volatile uint8_t *b1 = (volatile uint8_t *)(SRAM_TEST_ADDR0 + 1U);
    volatile uint32_t *w1 = (volatile uint32_t *)SRAM_TEST_ADDR1;

    *w0 = 0x12345678U;
    uint32_t r0 = *w0;

    *b1 = 0xABU; /* Ghi 1 byte le vao lane 1 -> test nhanh RMW trong sram.v */
    uint32_t r_rmw = *w0;

    *w1 = 0xCAFEBABEU;
    uint32_t r1 = *w1;

    int ok = (r0 == 0x12345678U) && (r_rmw == 0x1234AB78U) && (r1 == 0xCAFEBABEU);

    uart_puts("\n[1] SRAM TEST\n");
    uart_puts("  W0=12345678 R0=");
    uart_puthex32(r0);
    uart_puts(" | RMW_EXP=1234ab78 GOT=");
    uart_puthex32(r_rmw);
    uart_puts(" | R1=");
    uart_puthex32(r1);
    uart_puts(ok ? " => [PASS]\n" : " => [FAIL]\n");
    return ok;
}

/* =========================================================================
 * 2. TEST TIMER (One-Shot + Auto-Reload)
 * ========================================================================= */
static int test_timer(void)
{
    /* --- 2A. Che do One-Shot --- */
    TIMER_CTRL = 0x00U;
    TIMER_STATUS = 0x01U; /* Xoa co timeout (W1C) */
    TIMER_CNT = 0x00U;
    TIMER_CMP = 2000U;  /* 2000 chu ky = 40 us @ 50 MHz */
    TIMER_CTRL = 0x01U; /* EN=1, AUTO_RELOAD=0 */

    uint32_t cnt_mid = TIMER_CNT; /* Doc gia tri dang dem giua chung */

    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }

    uint32_t st_hit = TIMER_STATUS;
    uint32_t ctrl_end = TIMER_CTRL;
    uint32_t cnt_end = TIMER_CNT;

    TIMER_STATUS = 0x01U; /* Xoa co bang W1C */
    uint32_t st_clr = TIMER_STATUS;

    int ok_os = (cnt_mid > 0U) && (cnt_mid < 2000U) &&
                (st_hit == 1U) && (ctrl_end == 0U) &&
                (cnt_end == 0U) && (st_clr == 0U);

    /* --- 2B. Che do Auto-Reload --- */
    TIMER_CNT = 0x00U;
    TIMER_CMP = 300U;
    TIMER_CTRL = 0x03U; /* EN=1, AUTO_RELOAD=1 */

    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }
    uint32_t hit1 = TIMER_STATUS;
    TIMER_STATUS = 0x01U;

    while ((TIMER_STATUS & 0x01U) == 0U)
    {
    }
    uint32_t hit2 = TIMER_STATUS;
    uint32_t ctrl_ar = TIMER_CTRL;

    TIMER_CTRL = 0x00U; /* Dung timer */
    TIMER_STATUS = 0x01U;

    int ok_ar = (hit1 == 1U) && (hit2 == 1U) && (ctrl_ar == 3U);
    int ok = ok_os && ok_ar;

    uart_puts("\n[2] TIMER TEST\n");
    uart_puts("  OneShot(CMP=2000): CNT_MID=");
    uart_putdec(cnt_mid);
    uart_puts(" HIT=");
    uart_putdec(st_hit);
    uart_puts(" CTRL_END=");
    uart_putdec(ctrl_end);
    uart_puts(" CNT_END=");
    uart_putdec(cnt_end);
    uart_puts(" CLR=");
    uart_putdec(st_clr);
    uart_puts(ok_os ? " [OK]\n" : " [FAIL]\n");

    uart_puts("  AutoRel(CMP=300) : HIT1=");
    uart_putdec(hit1);
    uart_puts(" HIT2=");
    uart_putdec(hit2);
    uart_puts(" CTRL=");
    uart_putdec(ctrl_ar);
    uart_puts(ok_ar ? " [OK]\n" : " [FAIL]\n");

    return ok;
}

/* =========================================================================
 * 3. TEST GPIO (OE, OUT 2 muc + doc IN dong bo 2-FF)
 * ========================================================================= */
static int test_gpio(void)
{
    GPIO_OE = 0xF0U;
    GPIO_OUT = 0x5AU;
    uint8_t oe1 = (uint8_t)(GPIO_OE & 0xFFU);
    uint8_t out1 = (uint8_t)(GPIO_OUT & 0xFFU);

    GPIO_OE = 0xFFU;
    GPIO_OUT = 0xA5U;
    uint8_t oe2 = (uint8_t)(GPIO_OE & 0xFFU);
    uint8_t out2 = (uint8_t)(GPIO_OUT & 0xFFU);

    uint8_t in_val = (uint8_t)(GPIO_IN & 0xFFU);

    int ok = (oe1 == 0xF0U) && (out1 == 0x5AU) &&
             (oe2 == 0xFFU) && (out2 == 0xA5U) &&
             (in_val == 0x3CU); /* Khop gia tri gpio_in=8'h3C tu top_tb.v */

    uart_puts("\n[3] GPIO TEST\n");
    uart_puts("  Step1: OE=");
    uart_puthex8(oe1);
    uart_puts(" OUT=");
    uart_puthex8(out1);
    uart_puts(" | Step2: OE=");
    uart_puthex8(oe2);
    uart_puts(" OUT=");
    uart_puthex8(out2);
    uart_puts(" | IN=");
    uart_puthex8(in_val);
    uart_puts(" (EXP=3c)");
    uart_puts(ok ? " => [PASS]\n" : " => [FAIL]\n");
    return ok;
}

/* =========================================================================
 * 4. DRIVER & TEST SHA-256 (do so chu ky bang chinh Timer phan cung)
 * ========================================================================= */
static void timer_stopwatch_start(void)
{
    TIMER_CTRL = 0x00U;
    TIMER_STATUS = 0x01U;
    TIMER_CMP = 0xFFFFFFFFU;
    TIMER_CNT = 0x00U;
    TIMER_CTRL = 0x01U;
}

static uint32_t timer_stopwatch_stop(void)
{
    TIMER_CTRL = 0x00U;
    return TIMER_CNT;
}

static void sha256_wait_ready(void)
{
    while ((SHA_CTRL_STAT & 0x01U) == 0U)
    {
    }
}

static void sha256_finish(uint32_t out[8])
{
    sha256_wait_ready();
    SHA_CTRL_STAT = 0x02U; /* DONE */

    /* Chan doc nham hash_valid cu (=1) khi chay noi tiep khong reset */
    while ((SHA_CTRL_STAT & 0x02U) != 0U)
    {
    }

    /* Cho hash_valid moi len 1 */
    while ((SHA_CTRL_STAT & 0x02U) == 0U)
    {
    }

    for (uint32_t j = 0; j < 8U; j++)
    {
        out[j] = SHA_HASH(j);
    }
}

static uint32_t sha256_compute_bytes(const uint8_t *msg, uint32_t len, uint32_t out[8])
{
    SHA_CTRL_STAT = 0x01U; /* START */
    sha256_wait_ready();

    timer_stopwatch_start();

    uint32_t i = 0;
    while (i + 4U <= len)
    {
        uint32_t w = ((uint32_t)msg[i] << 24) |
                     ((uint32_t)msg[i + 1] << 16) |
                     ((uint32_t)msg[i + 2] << 8) |
                     ((uint32_t)msg[i + 3]);
        sha256_wait_ready();
        SHA_DATA_WORD = w;
        i += 4U;
    }

    uint32_t rem = len - i;
    for (uint32_t k = 0; k < rem; k++)
    {
        volatile uint8_t *lane_ptr = (volatile uint8_t *)(SHA_BASE + 0x04U + (3U - k));
        sha256_wait_ready();
        *lane_ptr = msg[i + k];
    }

    sha256_finish(out);
    return timer_stopwatch_stop();
}

static uint32_t sha256_compute_repeat(uint32_t word_be, uint32_t word_count, uint32_t out[8])
{
    SHA_CTRL_STAT = 0x01U; /* START */
    sha256_wait_ready();

    timer_stopwatch_start();

    for (uint32_t i = 0; i < word_count; i++)
    {
        sha256_wait_ready();
        SHA_DATA_WORD = word_be;
    }

    sha256_finish(out);
    return timer_stopwatch_stop();
}

static int report_sha(const char *name, const uint32_t got[8], const uint32_t exp[8], uint32_t cycles)
{
    int ok = 1;
    for (int i = 0; i < 8; i++)
    {
        if (got[i] != exp[i])
        {
            ok = 0;
            break;
        }
    }

    uart_puts("  ");
    uart_puts(name);
    uart_puts(" (");
    uart_putdec(cycles);
    uart_puts(" cyc) ");
    uart_puts(ok ? "[PASS]\n" : "[FAIL]\n");
    uart_puts("    EXP: ");
    uart_puthash(exp);
    uart_putc('\n');
    uart_puts("    GOT: ");
    uart_puthash(got);
    uart_putc('\n');
    return ok;
}

/* =========================================================================
 * MAIN
 * ========================================================================= */
int main(void)
{
    int all_ok = 1;
    uint32_t hash[8];
    uint32_t cyc;

    uart_puts("========== RISC-V SoC FULL TEST ==========\n");

    if (!test_sram())
        all_ok = 0;
    if (!test_timer())
        all_ok = 0;
    if (!test_gpio())
        all_ok = 0;

    uart_puts("\n[4] SHA-256 ACCELERATOR TEST (6 CASES)\n");

    cyc = sha256_compute_bytes((const uint8_t *)MSG_T1, 11U, hash);
    if (!report_sha("T1 toi_yeu_uit", hash, EXP_T1, cyc))
        all_ok = 0;

    cyc = sha256_compute_bytes((const uint8_t *)MSG_T2, 8U, hash);
    if (!report_sha("T2 tanprodz", hash, EXP_T2, cyc))
        all_ok = 0;

    cyc = sha256_compute_bytes((const uint8_t *)MSG_T3, 13U, hash);
    if (!report_sha("T3 thacomobihome", hash, EXP_T3, cyc))
        all_ok = 0;

    cyc = sha256_compute_repeat(0x61616161U, 250U, hash);
    if (!report_sha("T4 1000x'a'", hash, EXP_T4, cyc))
        all_ok = 0;

    cyc = sha256_compute_bytes((const uint8_t *)0, 0U, hash);
    if (!report_sha("T5 empty", hash, EXP_T5, cyc))
        all_ok = 0;

    cyc = sha256_compute_bytes((const uint8_t *)MSG_T6, 56U, hash);
    if (!report_sha("T6 NIST_56B", hash, EXP_T6, cyc))
        all_ok = 0;

    uart_puts("\n==========================================\n");
    if (all_ok)
    {
        uart_puts("SUMMARY: ALL TESTS PASSED!\n");
        GPIO_OUT = 0xAAU; /* Ma bao PASS cho top_tb.v */
    }
    else
    {
        uart_puts("SUMMARY: SOME TESTS FAILED!\n");
        GPIO_OUT = 0xEEU; /* Ma bao FAIL cho top_tb.v */
    }
    uart_puts("==========================================\n");

    return 0;
}