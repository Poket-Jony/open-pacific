
.class public Lcom/oculus/bleremote/VirtualRemoteTest;
.super Ljava/lang/Object;
.implements Ljava/lang/Runnable;

.field private final remote:Lcom/oculus/bleremote/RemoteDevice;

.method public constructor <init>(Lcom/oculus/bleremote/RemoteDevice;)V
    .locals 0
    invoke-direct {p0}, Ljava/lang/Object;-><init>()V
    iput-object p1, p0, Lcom/oculus/bleremote/VirtualRemoteTest;->remote:Lcom/oculus/bleremote/RemoteDevice;
    return-void
.end method

.method public run()V
    .locals 1
    iget-object v0, p0, Lcom/oculus/bleremote/VirtualRemoteTest;->remote:Lcom/oculus/bleremote/RemoteDevice;
    invoke-virtual {v0}, Lcom/oculus/bleremote/RemoteDevice;->virtualTestConnect()V
    return-void
.end method
