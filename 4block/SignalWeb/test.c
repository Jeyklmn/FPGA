#include <assert.h>
#include "signal.h"
int main(void){
    unsigned s;
    assert(calculate(1000,1500,0,2,&s)==2500 && !s);
    assert(calculate(4095,1,0,2,&s)==4095 && s==1);
    assert(calculate(4095,4095,1,2,&s)==1365 && !s);
    assert(calculate(1000,500,1,2,&s)==2730 && !s);
    assert(calculate(4095,16,1,2,&s)==4095 && s==1);
    assert(calculate(2000,0,1,2,&s)==0 && s==2);
    assert(calculate(1500,0,2,3,&s)==500 && !s);
    assert(calculate(4095,4095,3,2,&s)==4095 && !s);
}
