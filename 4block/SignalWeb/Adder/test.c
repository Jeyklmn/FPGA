#include <assert.h>
#include "signal.h"
int main(void){
    unsigned s;
    assert(add_samples(1000,1500,&s)==2500 && !s);
    assert(add_samples(4095,0,&s)==4095 && !s);
    assert(add_samples(4095,4095,&s)==4095 && s==1);
}
