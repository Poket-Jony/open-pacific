#include <linux/input.h>
#include <sys/ioctl.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <signal.h>
#include <poll.h>
#include <errno.h>

#define STATE "/data/user/0/com.oculus.os.trackingservice/virtual_xbox_state"

static volatile sig_atomic_t running=1;

static int lx=32768,ly=32768;
static int rx=32768,ry=32768;
static int buttons=0;
static int rsx=32768,rsy=32768;
static int hx=0,hy=0;
static int rb=0,rt=0,lt_pressed=0;

static void stop(int sig) {
    running=0;
}

static int bit(int code) {
    switch(code) {
        case BTN_GAMEPAD: return 1;
        case BTN_EAST: return 2;
        case BTN_NORTH: return 4;
        case BTN_WEST: return 8;
        case BTN_START: return 16;
        case BTN_THUMBL: return 32;
        case BTN_THUMBR: return 64;
    }
    return 0;
}

static int hat(int v) {
    return v<0 ? 0 : v>0 ? 65535 : 32768;
}

static int axisval(int fd,int code,int fallback) {
    struct input_absinfo a;

    if(ioctl(fd,EVIOCGABS(code),&a)<0)
        return fallback;

    return a.value;
}

static void syncstate(int fd) {
    lx=axisval(fd,ABS_X,32768);
    ly=axisval(fd,ABS_Y,32768);
    rsx=axisval(fd,ABS_Z,32768);
    rsy=axisval(fd,ABS_RZ,32768);
    rt=axisval(fd,ABS_GAS,0);
    hx=axisval(fd,ABS_HAT0X,0);
    hy=axisval(fd,ABS_HAT0Y,0);
    rx=hx ? hat(hx) : 32768;
    ry=hy ? hat(-hy) : 32768;

    unsigned char keys[(KEY_MAX+8)/8]={0};

    buttons=0;

    if(ioctl(fd,EVIOCGKEY(sizeof(keys)),keys)>=0) {
        for(int i=0;i<=KEY_MAX;i++)
            if(keys[i/8]&(1<<(i%8)))
                buttons|=bit(i);

        rb=(keys[BTN_TR/8]>>(BTN_TR%8))&1;
    }
}

static void publish(void) {
    char buf[128];

    int n=snprintf(buf,sizeof(buf),
        "%d %d %d %d %d\n",
        lx,ly,rx,ry,buttons);

    int f=open(STATE,O_WRONLY|O_TRUNC);

    if(f>=0) {
        write(f,buf,n);
        close(f);
    }

    n=snprintf(buf,sizeof(buf),
        "%d %d %d %d\n",
        rsx,rsy,rb,rt);

    f=open("/data/user/0/com.oculus.os.trackingservice/virtual_xbox_position",
        O_WRONLY|O_TRUNC);

    if(f>=0) {
        write(f,buf,n);
        close(f);
    }

}

int main(int argc,char **argv) {
    const char *dev=argc>1 ?
        argv[1] : "/dev/input/event5";

    signal(SIGTERM,stop);
    signal(SIGINT,stop);
    signal(SIGHUP,SIG_IGN);

    int fd=open(dev,O_RDONLY|O_NONBLOCK);

    if(fd<0) {
        perror("open");
        return 1;
    }

    char name[256]={0};

    ioctl(fd,EVIOCGNAME(sizeof(name)),name);

    if(!strstr(name,"Xbox Wireless Controller")) {
        fprintf(stderr,"Wrong device: %s\n",name);
        close(fd);
        return 1;
    }

    if(ioctl(fd,EVIOCGRAB,1)<0) {
        perror("EVIOCGRAB");
        close(fd);
        return 1;
    }

    printf("EXCLUSIVE GRAB OK: %s\n",name);
    fflush(stdout);

    syncstate(fd);
    publish();

    struct pollfd p={fd,POLLIN,0};
    int dropped=0;

    while(running) {
        int result=poll(&p,1,200);

        if(result<0) {
            if(errno==EINTR) continue;
            break;
        }

        if(p.revents&(POLLERR|POLLHUP|POLLNVAL))
            break;

        if(result==0) continue;

        struct input_event events[32];

        ssize_t n=read(fd,events,sizeof(events));

        if(n<0) {
            if(errno==EAGAIN || errno==EINTR)
                continue;
            break;
        }

        if(n==0) break;

        for(int i=0;i<n/sizeof(events[0]);i++) {
            struct input_event *e=&events[i];

            if(e->type==EV_SYN) {
                if(e->code==SYN_DROPPED)
                    dropped=1;

                if(e->code==SYN_REPORT) {
                    if(dropped) syncstate(fd);
                    rx=hx ? hat(hx) : 32768;
                    ry=hy ? hat(-hy) : 32768;
                    dropped=0;
                    publish();
                }
                continue;
            }

            if(dropped) continue;

            if(e->type==EV_ABS) {
                switch(e->code) {
                    case ABS_X:
                        lx=e->value; break;
                    case ABS_Y:
                        ly=e->value; break;

                    case ABS_BRAKE:
                        if(e->value>=512 && !lt_pressed) {
                            lt_pressed=1;
                            system("/system/bin/input keyevent 25");
                        }
                        if(e->value<256)
                            lt_pressed=0;
                        break;
                    case ABS_GAS:
                        rt=e->value; break;
                    case ABS_Z:
                        rsx=e->value; break;
                    case ABS_RZ:
                        rsy=e->value; break;
                    case ABS_HAT0X:
                        hx=e->value; break;
                    case ABS_HAT0Y:
                        hy=e->value; break;
                }
            }


            if(e->type==EV_KEY) {
                if(e->code==BTN_TL) {
                    if(e->value==1)
                        system("/system/bin/input keyevent 24");
                    continue;
                }

                if(e->code==BTN_SELECT) {
                    if(e->value==1) {
                        printf("SELECT: WAKEUP\\n");
                        fflush(stdout);
                        system("/system/bin/input keyevent 224");
                    }
                    continue;
                }

                if(e->code==BTN_TR)
                    rb=e->value!=0;

                int b=bit(e->code);

                if(e->value)
                    buttons|=b;
                else
                    buttons&=~b;
            }
        }
    }

    lx=ly=rx=ry=32768;
    buttons=0;
    rsx=rsy=32768;
    rb=rt=0;
    publish();

    ioctl(fd,EVIOCGRAB,0);
    close(fd);

    return 0;
}
