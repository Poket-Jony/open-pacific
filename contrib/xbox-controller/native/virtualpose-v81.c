#include <errno.h>
#include "virtualpose.c"
#include <math.h>
#include <dlfcn.h>
#include <android/log.h>

typedef void (*UpdateRemote)(
    void *, uint64_t, const void *);

static uintptr_t cachedRemote=0;
static uintptr_t cachedHost=0;
static uintptr_t shared=0;
static uint64_t remoteId=0;
static UpdateRemote updateRemote=NULL;

static float yawOffset=0;
static float pitchOffset=0;
static float headYaw=0;
static float worldYaw=0;
static float worldPitch=0;
static int worldReady=0;

static float side=0.16f;
static float height=-0.20f;
static float depth=0.45f;


static int remoteSlot=-1;
static int ticks=0;
static int warned=0;

static float clampf(float v,float a,float b) {
    return fmaxf(a,fminf(v,b));
}

static float axis(int v) {
    float x=clampf((v-32768)/32768.0f,-1,1);
    if(fabsf(x)<0.125f) return 0;
    return copysignf((fabsf(x)-0.125f)/0.875f,x);
}

static int snapshot(uintptr_t p,unsigned char *out) {
    for(int i=0;i<8;i++) {
        uint32_t seq=atomic_load_explicit(
            (_Atomic uint32_t *)(p+4),
            memory_order_acquire);

        memcpy(out,(void *)(p+8+(seq&1)*176),176);

        atomic_thread_fence(memory_order_acquire);

        if(seq==atomic_load_explicit(
            (_Atomic uint32_t *)p,
            memory_order_acquire))
            return out[0]!=0;
    }
    return 0;
}

static int initialize(uintptr_t p) {
    uintptr_t host, base, table, fn;
    uint64_t id;
    Dl_info info;

    if(!readable(p,384)) return 0;

    memcpy(&host,(void *)(p+296),8);
    memcpy(&id,(void *)(p+376),8);

    if(!readable(host,88)) return 0;

    memcpy(&base,(void *)(host+40),8);
    memcpy(&table,(void *)host,8);

    if(!readable(base,1280)) return 0;
    if(!readable(table,88)) return 0;

    memcpy(&fn,(void *)(table+80),8);

    if(!dladdr((void *)fn,&info) ||
       !info.dli_sname ||
       !strstr(info.dli_sname,"UpdateRemoteSensors"))
        return 0;

    int slot=-1;

    for(int i=0;i<2;i++) {
        uint64_t registered;
        memcpy(&registered,
               (void *)(base+72+i*72),8);

        if(registered==id && id!=0)
            slot=i;
    }

    if(slot<0) return 0;

    cachedRemote=p;
    cachedHost=host;
    shared=base;
    remoteId=id;
    remoteSlot=slot;
    updateRemote=(UpdateRemote)fn;

    yawOffset=0;
    pitchOffset=0;

    __android_log_print(ANDROID_LOG_INFO,
        "VirtualPose","Direct pose ready, slot=%d",slot);

    return 1;
}

JNIEXPORT jboolean JNICALL
Java_com_oculus_bleremote_VirtualXbox_applyPose(
    JNIEnv *env,jclass cls,jlong pointer,
    jint lx,jint ly,jint buttons) {

    uintptr_t p=(uintptr_t)pointer;

    if(p!=cachedRemote || !updateRemote) {
        if(!initialize(p)) {
            if(!warned++) {
                __android_log_print(ANDROID_LOG_WARN,
                    "VirtualPose","Direct init failed");
            }
            return JNI_FALSE;
        }
    }

    _Alignas(16) unsigned char head[176];
    _Alignas(16) unsigned char remote[176];

    if(!snapshot(shared+200,head))
        return JNI_FALSE;

    if(!snapshot(shared+560+360*remoteSlot,remote))
        return JNI_FALSE;

    uint32_t flags;
    memcpy(&flags,head+4,4);

    if((flags&5)!=5) return JNI_FALSE;

    float q[4];
    memcpy(q,head+40,16);

    float norm=q[0]*q[0]+q[1]*q[1]+
               q[2]*q[2]+q[3]*q[3];

    if(!(norm>0.8f && norm<1.2f))
        return JNI_FALSE;

    float n=1.0f/sqrtf(norm);
    float x=q[0]*n,y=q[1]*n;
    float z=q[2]*n,w=q[3]*n;

    float fx=-2*(x*z+w*y);
    float fy=2*(w*x-y*z);
    float fz=-(1-2*(x*x+y*y));

    if(fx*fx+fz*fz>0.0001f)
        headYaw=atan2f(-fx,-fz);

    float headPitch=asinf(clampf(fy,-1,1));


    if(!worldReady || (buttons&64)) {
        worldYaw=headYaw;
        worldPitch=headPitch;
        worldReady=1;
    } else {
        worldYaw-=axis(lx)*0.012f;
        worldPitch-=axis(ly)*0.012f;
    }

    float delta=worldYaw-headYaw;

    yawOffset=clampf(
        atan2f(sinf(delta),cosf(delta)),
        -0.52f,0.52f);

    pitchOffset=clampf(
        worldPitch-headPitch,
        -0.35f,0.35f);

    float yaw=headYaw+yawOffset;

    float pitch=clampf(
        headPitch+pitchOffset,
        -1.50f,1.50f);

    worldYaw=yaw;
    worldPitch=pitch;

    float cy=cosf(yaw*0.5f);
    float sy=sinf(yaw*0.5f);
    float cp=cosf(pitch*0.5f);
    float sp=sinf(pitch*0.5f);

    float target[4]={
        cy*sp,
        sy*cp,
        -sy*sp,
        cy*cp
    };

    memcpy(remote+40,target,16);

    memset(remote+56,0,60);

    int rsx=32768,rsy=32768,rb=0,rt=0;
    int readCount=-1,readError=0;

    FILE *f=fopen(
        "/data/user/0/com.oculus.os.trackingservice/virtual_xbox_position",
        "r");

    if(!f) readError=errno;

    if(f) {
        readCount=fscanf(f,"%d %d %d %d",
                  &rsx,&rsy,&rb,&rt);

        if(readCount!=4) {
            rsx=rsy=32768;
            rb=rt=0;
        }
        fclose(f);
    }

    if(buttons&64) {
        side=0.16f;
        height=-0.20f;
        depth=0.45f;
    } else {
        side=clampf(
            side+axis(rsx)*0.004f,
            -0.40f,0.40f);

        depth=clampf(
            depth-axis(rsy)*0.004f,
            0.20f,0.90f);

        float down=clampf(rt/1023.0f,0,1);

        if(rt<64) down=0;

        height=clampf(
            height+((rb?1.0f:0.0f)-down)*0.004f,
            -0.45f,0.30f);
    }

    float c=cosf(headYaw);
    float h=sinf(headYaw);

    float position[3]={
        c*side-h*depth,
        height,
        -h*side-c*depth
    };

    memcpy(remote+56,position,12);

    uint32_t status;
    memcpy(&status,remote+4,4);

    status|=0xA;

    memcpy(remote+4,&status,4);


    memcpy(remote+120,head+120,8);

    memcpy(remote+136,head+136,28);

    updateRemote((void *)cachedHost,remoteId,remote);

    if(++ticks%100==0) {

        __android_log_print(ANDROID_LOG_INFO,
            "VirtualPose",
            "INPUT count=%d errno=%d RX=%d RY=%d RB=%d RT=%d buttons=%d",
            readCount,readError,
            rsx,rsy,rb,rt,buttons);

        __android_log_print(ANDROID_LOG_INFO,
            "VirtualPose",
            "Pose XYZ=%.2f %.2f %.2f",
            side,height,depth);
    }

    return JNI_TRUE;
}
