    iget-boolean v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualTestConnected:Z

    if-eqz v0, :virtual_disconnect_done

    const/4 v0, 0x0
    iput-boolean v0, p0, Lcom/oculus/bleremote/RemoteDevice;->virtualTestConnected:Z

    invoke-virtual {p0}, Lcom/oculus/bleremote/RemoteDevice;->nativeOnRemoteDisconnected()V

    :virtual_disconnect_done
