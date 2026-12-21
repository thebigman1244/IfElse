int ifelse_c_bridge(int value)
{
    if (value < 0) {
        return -1;
    } else if (value == 0) {
        return 0;
    } else {
        return value * 3;
    }
}
