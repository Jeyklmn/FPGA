#pragma once
// Sum two 12-bit samples, saturating at the maximum DAC code.
static unsigned add_samples(unsigned a,unsigned b,unsigned *status){
    unsigned sum=a+b;
    *status=sum>4095;
    return *status?4095:sum;
}
