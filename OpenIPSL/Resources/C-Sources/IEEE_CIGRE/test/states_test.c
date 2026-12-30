/*
File: states_test.c (OpenIPSL, Resources/C-Sources/IEEE_CIGRE/test)

Test of the adapter's state snapshots on states of all three types, through the test library StatesTest
(test/states_model.c with the adapter, -DOIPSL_PREFIX=StatesTest; see CMakeLists.txt). It checks the order of
getStates and setStates (double, float, int), the conversions (float states rounded to float, int states
rounded and saturated), and that an instance created from a snapshot continues the original bit for bit.
Messages printed by the library on stderr during the conversion checks are expected.
Exit code: number of failed checks (0 = pass).

Copyright (c) 2016-2026 Luigi Vanfretti, ALSETLab (formerly SmarTS Lab) and contributors.
BSD 3-Clause License, see the LICENSE file of OpenIPSL.
*/
#include <limits.h>
#include <math.h>
#include <stdio.h>

#include "ieee_cigre_export.h"
#include "oipsl_cigre_adapter.h"

#define create_ OIPSL_FUNCTION(_oipsl_create)
#define free_ OIPSL_FUNCTION(_oipsl_free)
#define step_ OIPSL_FUNCTION(_oipsl_step)
#define count_ OIPSL_FUNCTION(_oipsl_count)
#define getStates_ OIPSL_FUNCTION(_oipsl_getStates)
#define setStates_ OIPSL_FUNCTION(_oipsl_setStates)
#define createWithStates_ OIPSL_FUNCTION(_oipsl_createWithStates)

#define N_STATES 5

static int failures = 0;
static int checks = 0;

static void check(int condition, const char* what)
{
    checks++;
    if (condition) {
        printf("ok      %s\n", what);
    } else {
        failures++;
        printf("FAILED  %s\n", what);
    }
    fflush(stdout);
}

static void checkReal(double value, double expected, const char* what)
{
    char text[512];
    snprintf(text, sizeof(text), "%.300s = %.17g (expected %.17g, exactly)", what, value, expected);
    check(value == expected, text);
}

int main(void)
{
    double p[1] = {2.0};
    double u[1] = {0.0};
    double y0[1] = {3.0};
    double y[1];
    double yB[1];
    double x[N_STATES];
    double xB[N_STATES];
    double xSet[N_STATES];
    double d = 0.0;
    void* obj;
    void* objB;
    int k;

    printf("states_test for library %s\n", OIPSL_NAME);
    check(count_(OIPSL_COUNT_DOUBLE_STATES) == 2 && count_(OIPSL_COUNT_FLOAT_STATES) == 1
          && count_(OIPSL_COUNT_INT_STATES) == 2, "count(3), count(5), count(4) = 2 double, 1 float, 2 int states");
    obj = create_(p, 1, u, 1, y0, 1, 1);
    check(obj != NULL, "create(gain = 2, y0 = 3)");
    if (obj == NULL) {
        printf("%d checks, %d failed\n", checks, failures + 1);
        return failures + 1;
    }

    /* Order after Model_Initialize: doubles {0, 0}, float {0}, ints {3, 0} */
    check(getStates_(obj, x, N_STATES) == OIPSL_STATUS_OK, "getStates after create");
    checkReal(x[3], 3.0, "states[3] = IntStates[0] = rounded initial output");
    checkReal(x[0] + x[1] + x[2] + x[4], 0.0, "the other states are 0 after Model_Initialize");

    /* Three calls with u = 0.1, -0.25, 1/3: then check each state in its place */
    u[0] = 0.1;
    (void)step_(obj, 0.000, u, 1, y, 1);
    u[0] = -0.25;
    (void)step_(obj, 0.001, u, 1, y, 1);
    u[0] = 1.0 / 3.0;
    (void)step_(obj, 0.002, u, 1, y, 1);
    (void)getStates_(obj, x, N_STATES);
    checkReal(x[0], ((2.0 * 0.1) + (2.0 * -0.25)) + (2.0 * (1.0 / 3.0)), "states[0] = DoubleStates[0], sum of gain * u");
    checkReal(x[1], 1.0 / 3.0, "states[1] = DoubleStates[1], last u (double precision kept)");
    checkReal(x[2], (double)(((float)0.1 + (float)-0.25) + (float)(1.0 / 3.0)),
              "states[2] = FloatStates[0], sum of u in single precision");
    checkReal(x[3], 6.0, "states[3] = IntStates[0], 3 + three calls");
    checkReal(x[4], 1.0, "states[4] = IntStates[1], sign of the last u");

    /* A snapshot continues bit for bit */
    objB = createWithStates_(p, 1, u, 1, y0, 1, 1, x, N_STATES);
    check(objB != NULL, "createWithStates from these states");
    if (objB != NULL) {
        for (k = 3; k < 100; k++) {
            u[0] = sin(0.37 * k);
            (void)step_(obj, k * 0.001, u, 1, y, 1);
            (void)step_(objB, k * 0.001, u, 1, yB, 1);
            if (fabs(y[0] - yB[0]) > d) {
                d = fabs(y[0] - yB[0]);
            }
        }
        check(d == 0.0, "the instance created from the snapshot continues the original bit for bit (97 calls)");
        (void)getStates_(obj, x, N_STATES);
        (void)getStates_(objB, xB, N_STATES);
        check((x[0] == xB[0]) && (x[1] == xB[1]) && (x[2] == xB[2]) && (x[3] == xB[3]) && (x[4] == xB[4]),
              "the states of both instances are equal after 97 calls");
        free_(objB);
    }

    /* Conversions on setStates: float rounded to float; int rounded to the nearest integer and saturated */
    xSet[0] = 0.1;
    xSet[1] = -1e300;
    xSet[2] = 0.1;
    xSet[3] = 2.6;
    xSet[4] = 1e12;
    check(setStates_(obj, xSet, N_STATES) == OIPSL_STATUS_OK, "setStates with values that the conversions change");
    (void)getStates_(obj, x, N_STATES);
    checkReal(x[0], 0.1, "double state kept");
    checkReal(x[1], -1e300, "double state kept (no range limit)");
    checkReal(x[2], (double)(float)0.1, "float state rounded to float");
    checkReal(x[3], 3.0, "int state 2.6 rounded to 3");
    checkReal(x[4], (double)INT_MAX, "int state 1e12 saturated to INT_MAX");
    xSet[3] = -2.5;
    xSet[4] = -1e12;
    (void)setStates_(obj, xSet, N_STATES);
    (void)getStates_(obj, x, N_STATES);
    checkReal(x[3], -3.0, "int state -2.5 rounded away from zero to -3");
    checkReal(x[4], (double)INT_MIN, "int state -1e12 saturated to INT_MIN");
    free_(obj);

    printf("%d checks, %d failed\n", checks, failures);
    return failures;
}
