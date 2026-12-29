
.class public Lcom/oculus/bleremote/VirtualRemotePump;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final remote:Lcom/oculus/bleremote/RemoteDevice;
.field private final handler:Landroid/os/Handler;

.method public constructor <init>(Lcom/oculus/bleremote/RemoteDevice;)V
    .locals 2

    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/oculus/bleremote/VirtualRemotePump;->remote:Lcom/oculus/bleremote/RemoteDevice;

    new-instance v0, Landroid/os/Handler;

    invoke-static {}, Landroid/os/Looper;->getMainLooper()Landroid/os/Looper;
    move-result-object v1

    invoke-direct {v0,v1}, Landroid/os/Handler;-><init>(Landroid/os/Looper;)V

    iput-object v0, p0, Lcom/oculus/bleremote/VirtualRemotePump;->handler:Landroid/os/Handler;

    return-void
.end method

.method public start()V
    .locals 1

    iget-object v0, p0, Lcom/oculus/bleremote/VirtualRemotePump;->handler:Landroid/os/Handler;

    invoke-virtual {v0,p0}, Landroid/os/Handler;->post(Ljava/lang/Runnable;)Z

    return-void
.end method

.method public run()V
    .locals 3

    iget-object v0,p0,Lcom/oculus/bleremote/VirtualRemotePump;->remote:Lcom/oculus/bleremote/RemoteDevice;

    invoke-virtual {v0,p0}, Lcom/oculus/bleremote/RemoteDevice;->virtualPumpTick(Lcom/oculus/bleremote/VirtualRemotePump;)Z

    move-result v1
    if-eqz v1,:done

    iget-object v0,p0,Lcom/oculus/bleremote/VirtualRemotePump;->handler:Landroid/os/Handler;

    const-wide/16 v1,10

    invoke-virtual {v0,p0,v1,v2}, Landroid/os/Handler;->postDelayed(Ljava/lang/Runnable;J)Z

    :done
    return-void
.end method
