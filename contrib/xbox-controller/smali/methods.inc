.method virtualTestConnect()V
    .locals 5

    monitor-enter p0
    :try_start

    iget-boolean v4, p0, Lcom/oculus/bleremote/RemoteDevice;->connectionRequested:Z
    if-eqz v4, :done

    iget-wide v0, p0, Lcom/oculus/bleremote/RemoteDevice;->nativeDevicePtr:J
    const-wide/16 v2, 0x0
    cmp-long v4, v0, v2
    if-eqz v4, :done

    const-string v0, "VirtualRemote"
    const-string v1, "Connecting virtual controller"
    invoke-static {v0, v1}, Landroid/util/Log;->i(Ljava/lang/String;Ljava/lang/String;)I


    const/16 v0, 0x64
    invoke-virtual {p0, v0}, Lcom/oculus/bleremote/RemoteDevice;->nativeSetBatteryLevel(I)V

    const/4 v0, 0x5
    const-string v1, "00.00.00"
    const/4 v2, -0x1
    const/4 v3, 0x0

    invoke-virtual {p0, v0, v1, v2, v3}, Lcom/oculus/bleremote/RemoteDevice;->nativeOnRemoteConnected(ILjava/lang/String;I[B)V

    const/4 v0, 0x1
    iput-boolean v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualTestConnected:Z

    invoke-static {}, Lcom/oculus/bleremote/VirtualXbox;->reset()V

    new-instance v0, Lcom/oculus/bleremote/VirtualRemotePump;
    invoke-direct {v0, p0}, Lcom/oculus/bleremote/VirtualRemotePump;-><init>(Lcom/oculus/bleremote/RemoteDevice;)V

    iput-object v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualPump:Lcom/oculus/bleremote/VirtualRemotePump;

    invoke-virtual {v0}, Lcom/oculus/bleremote/VirtualRemotePump;->start()V



    :done
    :try_end
    .catchall {:try_start .. :try_end} :error

    monitor-exit p0
    return-void

    :error
    move-exception v0
    monitor-exit p0
    throw v0
.end method

.method virtualPumpTick(Lcom/oculus/bleremote/VirtualRemotePump;)Z
    .locals 6

    monitor-enter p0
    :try_start

    const/4 v5, 0x0

    iget-boolean v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualTestConnected:Z
    if-eqz v0, :done

    iget-object v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualPump:Lcom/oculus/bleremote/VirtualRemotePump;
    if-ne v0, p1, :done

    iget-wide v0, p0, Lcom/oculus/bleremote/RemoteDevice;->nativeDevicePtr:J
    const-wide/16 v2, 0x0
    cmp-long v4, v0, v2
    if-eqz v4, :done

    const/16 v0, 0x14

    new-array v1, v0, [B
    new-array v2, v0, [B

    fill-array-data v2, :sensor_data

    invoke-static {}, Landroid/os/SystemClock;->uptimeMillis()J
    move-result-wide v3
    long-to-int v0, v3

    int-to-byte v3, v0
    const/4 v4, 0x0

    aput-byte v3, v1, v4
    aput-byte v3, v2, v4

    ushr-int/lit8 v0, v0, 0x8
    int-to-byte v3, v0

    const/4 v4, 0x1
    aput-byte v3, v1, v4
    aput-byte v3, v2, v4


    invoke-static {v1,v2}, Lcom/oculus/bleremote/VirtualXbox;->fill([B[B)V
    invoke-static {v1, v2}, Lcom/oculus/bleremote/VirtualXbox;->neutralize([B[B)V


    invoke-static {}, Lcom/oculus/bleremote/VirtualXbox;->isDirectReady()Z

    move-result v0

    if-nez v0, :skip_virtual_gyro

    const/4 v0, 0x0
    invoke-virtual {p0, v0, v1}, Lcom/oculus/bleremote/RemoteDevice;->nativeOnRemotePacket(I[B)V

    :skip_virtual_gyro


    const/4 v0, 0x1
    invoke-virtual {p0, v0, v2}, Lcom/oculus/bleremote/RemoteDevice;->nativeOnRemotePacket(I[B)V
    invoke-direct/range {p0 .. p0}, Lcom/oculus/bleremote/RemoteDevice;->virtualPoseProbe()V

    const/4 v5, 0x1

    :done
    :try_end
    .catchall {:try_start .. :try_end} :error

    monitor-exit p0
    return v5

    :error
    move-exception v0
    monitor-exit p0
    throw v0

    :sensor_data
    .array-data 1
        0t
        0t
        0t
        0t
        -128t
        0t
        0t
        0t
        -56t
        0t
        0t
        0t
        0t
        0t
        -96t
        0t
        -96t
        0t
        23t
        0t
    .end array-data
.end method


.method private virtualPoseProbe()V
    .locals 2

    iget-wide v0, p0, Lcom/oculus/bleremote/RemoteDevice;->nativeDevicePtr:J

    invoke-static {v0, v1}, Lcom/oculus/bleremote/VirtualXbox;->probe(J)V

    return-void
.end method
