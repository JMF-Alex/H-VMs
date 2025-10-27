[string] $global:opt = "tect.vms.options.txt"
[string] $global:optvm = "vm-options.txt"
[int] $global:vmDiskTotal = 0

if (-not (Test-Path $env:USERPROFILE\$global:opt)) {
    # Lang
    Write-Output en > $env:USERPROFILE\$global:opt
}

[string] $global:lang = Get-Content -Path "$env:USERPROFILE\$global:opt" -TotalCount 1

Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

function ShowOptionsMenu {
    param (
        [string]$vmName
    )

    $optionsForm = New-Object System.Windows.Forms.Form
    if ($global:lang -eq "en") {
        $optionsForm.Text = "Options for $vmName"
    } elseif ($global:lang -eq "es") {
        $optionsForm.Text = "Opciones para $vmName"
    }
    $optionsForm.Size = New-Object System.Drawing.Size(300, 300)
    $optionsForm.StartPosition = "CenterScreen"

    $buttonStart = New-Object System.Windows.Forms.Button
    $buttonStart.Location = New-Object System.Drawing.Point(50, 20)
    $buttonStart.Size = New-Object System.Drawing.Size(200, 30)
    $vmState = Get-VM -Name $vmName | Select-Object -ExpandProperty State
    if ($vmState -eq "Running") {
        if ($global:lang -eq "en") {
            $buttonStart.Text = [char]0x25B6 + " Open"
        } elseif ($global:lang -eq "es") {
            $buttonStart.Text = [char]0x25B6 + " Abrir"
        }
    } else {
        if ($global:lang -eq "en") {
            $buttonStart.Text = [char]0x25B6 + " Start"
        } elseif ($global:lang -eq "es") {
            $buttonStart.Text = [char]0x25B6 + " Iniciar"
        }
    }
    $buttonStart.ForeColor = 'Green'
    $buttonStart.Add_Click({
        $optionsForm.Close()
        StartVM "$vmName"
    })
    $optionsForm.Controls.Add($buttonStart)

    $buttonStop = New-Object System.Windows.Forms.Button
    $buttonStop.Location = New-Object System.Drawing.Point(50, 60)
    $buttonStop.Size = New-Object System.Drawing.Size(200, 30)
    $vmState = Get-VM -Name $vmName | Select-Object -ExpandProperty State
    if ($global:lang -eq "en") {
        $buttonStop.Text = [char]0x23F9 + " Stop"
    } elseif ($global:lang -eq "es") {
        $buttonStop.Text = [char]0x23F9 + " Parar"
    }
    if ($vmState -eq "Running") {
        $buttonStop.ForeColor = 'Red'
        $buttonStop.Add_Click({
            $optionsForm.Close()
            Stop-VM -Name $vmName -Force
            ReloadVMList
        })
    } else {
        $buttonStop.ForeColor = 'Gray'
    }
    $optionsForm.Controls.Add($buttonStop)

    $buttonSettings = New-Object System.Windows.Forms.Button
    $buttonSettings.Location = New-Object System.Drawing.Point(50, 100)
    $buttonSettings.Size = New-Object System.Drawing.Size(200, 30)
    if ($global:lang -eq "en") {
        $buttonSettings.Text = [char]0x2699 + " Options"
    } elseif ($global:lang -eq "es") {
        $buttonSettings.Text = [char]0x2699 + " Opciones"
    }
    $buttonSettings.Add_Click({
        VMOptionsMenu $vmName
        $optionsForm.Close()
    })
    $optionsForm.Controls.Add($buttonSettings)

    $buttonDelete = New-Object System.Windows.Forms.Button
    $buttonDelete.Location = New-Object System.Drawing.Point(50, 140)
    $buttonDelete.Size = New-Object System.Drawing.Size(200, 30)
    if ($global:lang -eq "en") {
        $buttonDelete.Text = [char]0x274C + " Delete"
    } elseif ($global:lang -eq "es") {
        $buttonDelete.Text = [char]0x274C + " Borrar"
    }
    $buttonDelete.ForeColor = 'Red'
    $buttonDelete.Add_Click({
        if ($global:lang -eq "en") {
            $confirmation = [System.Windows.Forms.MessageBox]::Show("Are you sure you want to remove the VM '$vmName'?", "Confirm deletion", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
        } elseif ($global:lang -eq "es") {
            $confirmation = [System.Windows.Forms.MessageBox]::Show("¿Seguro que quieres eliminar la VM '$vmName'?", "Confirmar eliminación", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)
        }
        if ($confirmation -eq [System.Windows.Forms.DialogResult]::Yes) {
            $vm = Get-VM -Name $vmName -ErrorAction SilentlyContinue
            if ($vm) {
                if ($vm.State -eq 'Running') {
                    Stop-VM -Name $vmName -Force -TurnOff
                }

                Remove-VM -Name $vmName -Force
                
                Remove-Item -Path "$env:USERPROFILE\H-VMs\$vmName" -Recurse -Force
            }
            if ($global:lang -eq "en") {
                [System.Windows.Forms.MessageBox]::Show("VM '$vmName' successfully deleted.")
            } elseif ($global:lang -eq "es") {
                [System.Windows.Forms.MessageBox]::Show("VM '$vmName' eliminada correctamente.")
            }
            $optionsForm.Close()
            ReloadVMList
        }
    })
    $optionsForm.Controls.Add($buttonDelete)

    $buttonClose = New-Object System.Windows.Forms.Button
    $buttonClose.Location = New-Object System.Drawing.Point(50, 180)
    $buttonClose.Size = New-Object System.Drawing.Size(200, 30)
    if ($global:lang -eq "en") {
        $buttonClose.Text = [char]0x274C + " Close"
    } elseif ($global:lang -eq "es") {
        $buttonClose.Text = [char]0x274C + " Cerrar"
    }
    $buttonClose.ForeColor = 'DarkRed'
    $buttonClose.Add_Click({
        $optionsForm.Close()
    })
    $optionsForm.Controls.Add($buttonClose)

    $optionsForm.Add_Shown({$optionsForm.Activate()})
    [void]$optionsForm.ShowDialog()
}

function VMOptionsMenu {
    param (
        [string]$vmName
    )

    $configFile = "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"

    $vmOptions = Get-Content $configFile
    $vmDisk = $vmOptions[0]
    $vmRAM = $vmOptions[1]
    [string]$vmISO = $vmOptions[2]
    $vmCPU = $vmOptions[3]

    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Configuracion de VM: $vmName"
    $form.Width = 600
    $form.Height = 400
    $form.StartPosition = "CenterScreen"

    $tabControl = New-Object System.Windows.Forms.TabControl
    $tabControl.Dock = "Fill"
    $form.Controls.Add($tabControl)

    # --------------------- Pestaña General ---------------------
    $tabGeneral = New-Object System.Windows.Forms.TabPage
    $tabGeneral.Text = "General"
    $tabControl.Controls.Add($tabGeneral)

    $labelName = New-Object System.Windows.Forms.Label
    $labelName.Text = "Nombre:"
    $labelName.AutoSize = $true
    $labelName.Location = New-Object System.Drawing.Point(10, 10)
    $tabGeneral.Controls.Add($labelName)

    $textBoxName = New-Object System.Windows.Forms.TextBox
    $textBoxName.Text = "$vmName"
    $textBoxName.Location = New-Object System.Drawing.Point(60, 9)
    $textBoxName.Size = New-Object System.Drawing.Size(200, 20)
    $tabGeneral.Controls.Add($textBoxName)

    $buttonName = New-Object System.Windows.Forms.Button
    $buttonName.Text = "Guardar"
    $buttonName.Location = New-Object System.Drawing.Point(280, 7)
    $buttonName.Add_Click({
        $newName = $textBoxName.Text.Trim()
        if ($newName -ne "") {
            try {
                Stop-VM -Name $vmName -Force

                Remove-VMHardDiskDrive -VMName $vmName -ControllerType IDE -ControllerNumber 0 -ControllerLocation 0

                Rename-VM -Name $vmName -NewName $newName
                Rename-Item -Path "$env:USERPROFILE\H-VMs\$vmName" -NewName "$newName"

                $oldVhdxPath = "$env:USERPROFILE\H-VMs\$newName\$vmName.vhdx"
                $newVhdxPath = "$env:USERPROFILE\H-VMs\$newName\$newName.vhdx"

                if (Test-Path -Path $oldVhdxPath) {
                    Rename-Item -Path $oldVhdxPath -NewName "$newName.vhdx"
                } else {
                    throw "El archivo VHDX '$oldVhdxPath' no existe."
                }

                Add-VMHardDiskDrive -VMName $newName -Path $newVhdxPath -ControllerType IDE -ControllerNumber 0 -ControllerLocation 0
                Start-VM -Name $newName

                $form.Text = "Configurando VM: $newName"
                $vmName = $newName
                ReloadVMList
                $form.Close()
                [System.Windows.Forms.MessageBox]::Show("Nombre de la VM actualizado correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                [System.Windows.Forms.MessageBox]::Show("Error al actualizar el nombre de la VM: $_", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        } else {
            [System.Windows.Forms.MessageBox]::Show("Nombre no válido. Inténtalo de nuevo.", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    })
    $tabGeneral.Controls.Add($buttonName)

    # --------------------- Pestaña Disco y ISO ---------------------
    $tabDiskISO = New-Object System.Windows.Forms.TabPage
    $tabDiskISO.Text = "Disco"
    $tabControl.Controls.Add($tabDiskISO)

    $labelDisk = New-Object System.Windows.Forms.Label
    $labelDisk.Text = "Disco (GB):"
    $labelDisk.AutoSize = $true
    $labelDisk.Location = New-Object System.Drawing.Point(10, 10)
    $tabDiskISO.Controls.Add($labelDisk)

    $textBoxDisk = New-Object System.Windows.Forms.TextBox
    $textBoxDisk.Text = "$vmDisk"
    $textBoxDisk.Location = New-Object System.Drawing.Point(80, 8)
    $textBoxDisk.Size = New-Object System.Drawing.Size(100, 20)
    $tabDiskISO.Controls.Add($textBoxDisk)

    $buttonDisk = New-Object System.Windows.Forms.Button
    $buttonDisk.Text = "Guardar"
    $buttonDisk.Location = New-Object System.Drawing.Point(190, 6)
    $buttonDisk.Add_Click({
        $vmDisk = $textBoxDisk.Text
        if ([int]::TryParse($vmDisk, [ref]$null)) {
            try {
                $newSize = [long]$vmDisk * 1GB

                if ($newSize -lt 0) {
                    throw "El tamaño del disco no puede ser negativo."
                }
        
                Write-Host "Nuevo tamaño del disco (bytes): $newSize"

                Stop-VM -Name $vmName -Force -ErrorAction Stop

                $diskPath = "$env:USERPROFILE\H-VMs\$vmName\$vmName.vhdx"
                Dismount-VHD -Path $diskPath -ErrorAction SilentlyContinue

                Resize-VHD -Path $diskPath -SizeBytes $newSize -ErrorAction Stop

                SaveConfigFile $vmDisk $vmRAM $vmISO $vmCPU
                $form.Close()
                [System.Windows.Forms.MessageBox]::Show("Tamaño del disco configurado correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                Write-Host "Error: $_"
                [System.Windows.Forms.MessageBox]::Show("Error al cambiar el tamaño del disco: $_", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        } else {
            [System.Windows.Forms.MessageBox]::Show("Entrada no válida. Debes ingresar un número entero.", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    })
    $tabDiskISO.Controls.Add($buttonDisk)

    $buttonBrowseISO = New-Object System.Windows.Forms.Button
    $buttonBrowseISO.Text = "Examinar"
    $buttonBrowseISO.Location = New-Object System.Drawing.Point(250, 46)
    $buttonBrowseISO.Add_Click({
        $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
        $openFileDialog.Filter = "Archivos ISO (*.iso)|*.iso"
        $openFileDialog.Title = "Seleccionar Archivo ISO"
        if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $textBoxISO.Text = $openFileDialog.FileName
        }
    })
    $tabDiskISO.Controls.Add($buttonBrowseISO)

    $labelISO = New-Object System.Windows.Forms.Label
    $labelISO.Text = "ISO:"
    $labelISO.AutoSize = $true
    $labelISO.Location = New-Object System.Drawing.Point(10, 50)
    $tabDiskISO.Controls.Add($labelISO)

    $textBoxISO = New-Object System.Windows.Forms.TextBox
    $textBoxISO.Text = "$vmISO"
    $textBoxISO.Location = New-Object System.Drawing.Point(40, 48)
    $textBoxISO.Size = New-Object System.Drawing.Size(200, 20)
    $tabDiskISO.Controls.Add($textBoxISO)

    $buttonAttachISO = New-Object System.Windows.Forms.Button
    $buttonAttachISO.Text = "Guardar"
    $buttonAttachISO.Location = New-Object System.Drawing.Point(330, 46)
    $buttonAttachISO.Add_Click({
        $vmISO = $textBoxISO.Text
        if (Test-Path $vmISO -PathType Leaf) {
            SaveConfigFile $vmDisk $vmRAM $vmISO $vmCPU
            $form.Close()
            [System.Windows.Forms.MessageBox]::Show("ISO adjuntada correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [System.Windows.Forms.MessageBox]::Show("Ruta del archivo ISO no válida o no encontrado.", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    })
    $tabDiskISO.Controls.Add($buttonAttachISO)

    $buttonAddDisk = New-Object System.Windows.Forms.Button
    $buttonAddDisk.Location = New-Object System.Drawing.Point(440, 100)
    $buttonAddDisk.Size = New-Object System.Drawing.Size(25, 25)
    $buttonAddDisk.Text = [char]0x271A
    $buttonAddDisk.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonAddDisk.ForeColor = 'Green'
    $buttonAddDisk.Add_Click({
        CreateDisk $vmName
    })
    $tabDiskISO.Controls.Add($buttonAddDisk)

    $buttonReloadDisk = New-Object System.Windows.Forms.Button
    $buttonReloadDisk.Location = New-Object System.Drawing.Point(475, 140)
    $buttonReloadDisk.Size = New-Object System.Drawing.Size(25, 25)
    $buttonReloadDisk.Text = [char]0x21BB
    $buttonReloadDisk.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonReloadDisk.ForeColor = 'Blue'
    $buttonReloadDisk.Add_Click({
        LoadDisksData $vmName $vmISO
    })
    $tabDiskISO.Controls.Add($buttonReloadDisk)

    $buttonSettings = New-Object System.Windows.Forms.Button
    $buttonSettings.Location = New-Object System.Drawing.Point(440, 140)
    $buttonSettings.Size = New-Object System.Drawing.Size(25, 25)
    $buttonSettings.Text = [char]0x2699
    $buttonSettings.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonSettings.ForeColor = 'Gray'
    $buttonSettings.Add_Click({
        $selectedRow = $dataGridViewDisks.SelectedRows[0]
        if ($null -ne $selectedRow) {
            $SelectedDisk = $selectedRow.Cells["DiskName"].Value
            EditDisk $SelectedDisk $vmName $vmISO
        } else {
            [System.Windows.Forms.MessageBox]::Show("Por favor, selecciona un disco para editar.")
        }
    })
    $tabDiskISO.Controls.Add($buttonSettings)

    $buttonDeleteDisk = New-Object System.Windows.Forms.Button
    $buttonDeleteDisk.Location = New-Object System.Drawing.Point(440, 180)
    $buttonDeleteDisk.Size = New-Object System.Drawing.Size(25, 25)
    $buttonDeleteDisk.Text = [char]0x274C
    $buttonDeleteDisk.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonDeleteDisk.ForeColor = 'Red'
    $buttonDeleteDisk.Add_Click({
        $selectedRow = $dataGridViewDisks.SelectedRows[0]
        if ($null -ne $selectedRow) {
            $SelectedDisk = $selectedRow.Cells["DiskName"].Value
            DeleteDisk $SelectedDisk $vmName $vmISO
        } else {
            [System.Windows.Forms.MessageBox]::Show("Por favor, selecciona un disco para eliminar.")
        }
    })
    $tabDiskISO.Controls.Add($buttonDeleteDisk)

    $dataGridViewDisks = New-Object System.Windows.Forms.DataGridView
    $dataGridViewDisks.Location = New-Object System.Drawing.Point(10, 80)
    $dataGridViewDisks.Size = New-Object System.Drawing.Size(420, 150)
    $dataGridViewDisks.AllowUserToAddRows = $false
    $dataGridViewDisks.AllowUserToDeleteRows = $false
    $dataGridViewDisks.AllowUserToOrderColumns = $false
    $dataGridViewDisks.AllowUserToResizeRows = $false
    $dataGridViewDisks.RowHeadersVisible = $false
    $dataGridViewDisks.AutoSizeColumnsMode = 'Fill'
    $dataGridViewDisks.SelectionMode = 'FullRowSelect'
    $dataGridViewDisks.MultiSelect = $false
    $tabDiskISO.Controls.Add($dataGridViewDisks)

    $dataGridViewDisks.Columns.Add("DiskName", "Nombre")
    $dataGridViewDisks.Columns.Add("DiskSize", "Peso ($global:vmDiskTotal GB)")
    
    LoadDisksData $vmName $vmISO

    # --------------------- CPU ---------------------
    $tabCPU = New-Object System.Windows.Forms.TabPage
    $tabCPU.Text = "CPU"
    $tabControl.Controls.Add($tabCPU)

    $labelCPU = New-Object System.Windows.Forms.Label
    $labelCPU.Text = "CPU Cores:"
    $labelCPU.AutoSize = $true
    $labelCPU.Location = New-Object System.Drawing.Point(10, 10)
    $tabCPU.Controls.Add($labelCPU)

    $comboBoxCPU = New-Object System.Windows.Forms.ComboBox
    $comboBoxCPU.Location = New-Object System.Drawing.Point(80, 10)
    $comboBoxCPU.Size = New-Object System.Drawing.Size(200, 20)
    $comboBoxCPU.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList

    $availableThreads = (Get-WmiObject Win32_Processor).NumberOfLogicalProcessors

    1..$availableThreads | ForEach-Object {
        $comboBoxCPU.Items.Add($_)
    }

    $comboBoxCPU.SelectedIndex = ($vmCPU - 1)

    $tabCPU.Controls.Add($comboBoxCPU)

    $buttonCPU = New-Object System.Windows.Forms.Button
    $buttonCPU.Text = "Guardar"
    $buttonCPU.Location = New-Object System.Drawing.Point(290, 8)
    $buttonCPU.Add_Click({
        $vmCPU = $comboBoxCPU.SelectedItem
        if ($vmCPU -match '^\d+$') {
            Set-VMProcessor -VMName $vmName -Count $vmCPU
            SaveConfigFile $vmDisk $vmRAM $vmISO $vmCPU
            $form.Close()
            [System.Windows.Forms.MessageBox]::Show("Número de CPU configurado correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [System.Windows.Forms.MessageBox]::Show("Entrada no válida. Debes ingresar un número entero.", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    })
    $tabCPU.Controls.Add($buttonCPU)

    # --------------------- Memory ---------------------
    $tabMemory = New-Object System.Windows.Forms.TabPage
    $tabMemory.Text = "Memoria"
    $tabControl.Controls.Add($tabMemory)

    $labelRAM = New-Object System.Windows.Forms.Label
    $labelRAM.Text = "RAM (MB):"
    $labelRAM.AutoSize = $true
    $labelRAM.Location = New-Object System.Drawing.Point(10, 10)
    $tabMemory.Controls.Add($labelRAM)

    $textBoxRAM = New-Object System.Windows.Forms.TextBox
    $textBoxRAM.Text = "$vmRAM"
    $textBoxRAM.Location = New-Object System.Drawing.Point(90, 10)
    $textBoxRAM.Size = New-Object System.Drawing.Size(100, 20)
    $tabMemory.Controls.Add($textBoxRAM)

    $buttonRAM = New-Object System.Windows.Forms.Button
    $buttonRAM.Text = "Guardar"
    $buttonRAM.Location = New-Object System.Drawing.Point(200, 8)
    $buttonRAM.Add_Click({
        $newRAM = $textBoxRAM.Text.Trim()
        if ($newRAM -match '^\d+$') {
            try {
                $vmSetMemory = [int]$newRAM * 1MB
                Set-VMMemory -VMName $vmName -DynamicMemoryEnabled $false -StartupBytes $vmSetMemory
                SaveConfigFile $vmDisk $newRAM $vmISO $vmCPU
                ReloadVMList
                $form.Close()

                [System.Windows.Forms.MessageBox]::Show("RAM configurada correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
            } catch {
                [System.Windows.Forms.MessageBox]::Show("Error al actualizar la memoria de la VM: $_", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
            }
        } else {
            [System.Windows.Forms.MessageBox]::Show("Entrada no válida. Debes ingresar un número entero.", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        }
    })
    $tabMemory.Controls.Add($buttonRAM)

    function ShowInputDialog([string]$message) {
        $inputBox = New-Object System.Windows.Forms.InputBox
        $inputBox.StartPosition = "CenterScreen"
        $inputBox.Text = $message
        $inputBox.ShowDialog()
        return $inputBox.TextBox.Text
    }

    function SaveConfigFile($vmDisk, $vmRAM, $vmISO, $vmCPU) {
        Write-Output $vmDisk > $configFile
        Write-Output $vmRAM >> $configFile
        Write-Output $vmISO >> $configFile
        Write-Output $vmCPU >> $configFile
    }

    $form.ShowDialog() | Out-Null
}

function EditDisk($SelectedDisk, $vmName, $vmISO) {
    if ($SelectedDisk -eq "ISO") {
        [System.Windows.Forms.MessageBox]::Show("No puedes modificar el tamaño de la ISO", "Error", "OK", [System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Edit Disk Size"
    $form.Size = New-Object System.Drawing.Size(300, 150)
    
    # Create label
    $label = New-Object System.Windows.Forms.Label
    $label.Text = "New Disk Size (GB):"
    $label.Location = New-Object System.Drawing.Point(10, 20)
    $form.Controls.Add($label)
    
    # Create text box
    $textBox = New-Object System.Windows.Forms.TextBox
    $textBox.Location = New-Object System.Drawing.Point(150, 20)
    $form.Controls.Add($textBox)
    
    # Create Save button
    $saveButton = New-Object System.Windows.Forms.Button
    $saveButton.Text = "Save"
    $saveButton.Location = New-Object System.Drawing.Point(50, 70)
    $saveButton.Add_Click({
        $newSize = $textBox.Text
        if ([int]::TryParse($newSize, [ref]$null) -and [int]$newSize -gt 0) {
            $newSize = [long]$newSize * 1GB
            if ($newSize -lt 0) {
                throw "El tamaño del disco no puede ser negativo."
            }

            Stop-VM -Name $vmName -Force -ErrorAction Stop

            $diskPath = "$env:USERPROFILE\H-VMs\$vmName\$SelectedDisk"
            Dismount-VHD -Path $diskPath -ErrorAction SilentlyContinue

            Resize-VHD -Path $diskPath -SizeBytes $newSize -ErrorAction Stop
            Mount-VHD -Path $diskPath -ErrorAction Stop
            LoadDisksData $vmName $vmISO

            $form.Close()
            [System.Windows.Forms.MessageBox]::Show("Tamaño del disco configurado correctamente.", "Éxito", "OK", [System.Windows.Forms.MessageBoxIcon]::Information)
        } else {
            [System.Windows.Forms.MessageBox]::Show("Please enter a valid disk size.")
        }
    })
    $form.Controls.Add($saveButton)
    
    # Create Cancel button
    $cancelButton = New-Object System.Windows.Forms.Button
    $cancelButton.Text = "Cancel"
    $cancelButton.Location = New-Object System.Drawing.Point(150, 70)
    $cancelButton.Add_Click({
        $form.Close()
    })
    $form.Controls.Add($cancelButton)
    
    # Show the form
    $form.ShowDialog()
}

function LoadDisksData($vmName, $vmISO) {
    $dataGridViewDisks.Rows.Clear()

    if ($vmISO -and (Test-Path $vmISO -PathType Leaf)) {
        $isoSizeBytes = (Get-Item $vmISO).Length
        $isoSizeGB = [Math]::Round($isoSizeBytes / 1GB, 2)
        $global:vmDiskTotal += $isoSizeGB
        [String]$isoSizeGB += " GB"
        [void]$dataGridViewDisks.Rows.Add("ISO", $isoSizeGB)
    }

    $vm = Get-VM -Name $vmName

    if ($vm) {
        $ideDisks = $vm | Get-VMHardDiskDrive -ControllerType IDE

        foreach ($disk in $ideDisks) {
            $diskPath  = $disk.Path
            $diskName = Split-Path -Path $diskPath -Leaf
        
            if ($diskName -ne "$vmName.vhdx" -and $diskName -ne "$vmName.vhd") {
                try {
                    $diskSizeGB = Get-VHD -Path "$diskPath" | Select-Object @{Name="FileSizeGB";Expression={$_.FileSize/1GB}}, @{Name="MaxSizeGB";Expression={$_.Size/1GB}}

                    if ($diskSizeGB -match 'MaxSizeGB=(\d+)') {
                        $diskSizeGB = $matches[1]
                        $global:vmDiskTotal += $diskSizeGB
                        [String]$diskSizeGB += " GB"
                    }

                    [void]$dataGridViewDisks.Rows.Add($diskName, $diskSizeGB)
                } catch {
                    Write-Host "Error al obtener el tamaño máximo del disco ($diskName): $_"
                    [void]$dataGridViewDisks.Rows.Add($diskName, "ERROR")
                }
            } else {
                $diskSize = Get-Content -Path "$env:USERPROFILE\H-VMs\$vmName\$global:optvm" -TotalCount 1
                $global:vmDiskTotal += $diskSize
                [String]$diskSize = $diskSize + " GB"
                [void]$dataGridViewDisks.Rows.Add($diskName, $diskSize)
            }
        }            

        $scsiDisks = $vm | Get-VMHardDiskDrive -ControllerType SCSI

        foreach ($disk in $scsiDisks) {
            $diskPath  = $disk.Path
            $diskName = Split-Path -Path $diskPath -Leaf
        
            if ($diskName -ne "$vmName.vhdx" -and $diskName -ne "$vmName.vhd") {
                try {
                    $diskSizeGB = Get-VHD -Path "$diskPath" | Select-Object @{Name="FileSizeGB";Expression={$_.FileSize/1GB}}, @{Name="MaxSizeGB";Expression={$_.Size/1GB}}

                    if ($diskSizeGB -match 'MaxSizeGB=(\d+)') {
                        $diskSizeGB = $matches[1]
                        $global:vmDiskTotal += $diskSizeGB
                        [String]$diskSizeGB += " GB"
                    }

                    [void]$dataGridViewDisks.Rows.Add($diskName, $diskSizeGB)
                } catch {
                    Write-Host "Error al obtener el tamaño máximo del disco ($diskName): $_"
                    [void]$dataGridViewDisks.Rows.Add($diskName, "ERROR")
                }
            } else {
                $diskSize = Get-Content -Path "$env:USERPROFILE\H-VMs\$vmName\$global:optvm" -TotalCount 1
                $global:vmDiskTotal += $diskSize
                [String]$diskSize = $diskSize + " GB"
                [void]$dataGridViewDisks.Rows.Add($diskName, $diskSize)
            }
        }
    }

    foreach ($row in $dataGridViewDisks.Rows) {
        foreach ($cell in $row.Cells) {
            $cell.ReadOnly = $true
        }
    }
}

function CreateDisk($vmName) {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Configuración de VM: $vmName"
    $form.Width = 400
    $form.Height = 300
    $form.StartPosition = "CenterScreen"

    $tabControl = New-Object System.Windows.Forms.TabControl
    $tabControl.Dock = "Fill"
    $form.Controls.Add($tabControl)

    # --------------------- Pestaña General ---------------------
    $tabGeneral = New-Object System.Windows.Forms.TabPage
    $tabGeneral.Text = "Crear"
    $tabControl.Controls.Add($tabGeneral)

    # Contenido de la pestaña General
    $labelDiskName = New-Object System.Windows.Forms.Label
    $labelDiskName.Location = New-Object System.Drawing.Point(20, 60)
    $labelDiskName.Size = New-Object System.Drawing.Size(100, 20)
    $labelDiskName.Text = "Nombre:"
    $tabGeneral.Controls.Add($labelDiskName)
    
    $textBoxDiskName = New-Object System.Windows.Forms.TextBox
    $textBoxDiskName.Location = New-Object System.Drawing.Point(130, 60)
    $textBoxDiskName.Size = New-Object System.Drawing.Size(150, 20)
    $tabGeneral.Controls.Add($textBoxDiskName)
    
    $labelDiskSize = New-Object System.Windows.Forms.Label
    $labelDiskSize.Location = New-Object System.Drawing.Point(20, 90)
    $labelDiskSize.Size = New-Object System.Drawing.Size(100, 20)
    $labelDiskSize.Text = "Peso (GB):"
    $tabGeneral.Controls.Add($labelDiskSize)
    
    $textBoxDiskSize = New-Object System.Windows.Forms.TextBox
    $textBoxDiskSize.Location = New-Object System.Drawing.Point(130, 90)
    $textBoxDiskSize.Size = New-Object System.Drawing.Size(50, 20)
    $tabGeneral.Controls.Add($textBoxDiskSize)
    
    $buttonCreateDisk = New-Object System.Windows.Forms.Button
    $buttonCreateDisk.Location = New-Object System.Drawing.Point(50, 130)
    $buttonCreateDisk.Size = New-Object System.Drawing.Size(300, 30)
    $buttonCreateDisk.Text = "Crear"
    $tabGeneral.Controls.Add($buttonCreateDisk)

    $buttonCreateDisk.Add_Click({
        if (-not $textBoxDiskSize -or -not $textBoxDiskName) {
            [System.Windows.Forms.MessageBox]::Show("Error: El campo de tamaño del disco no está inicializado correctamente.", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            return
        }

        [string]$diskName = $textBoxDiskName.Text.Trim()
        [int]$diskSize = $textBoxDiskSize.Text.Trim()

        $diskSizeInt = [int]$diskSize
        if ($diskSizeInt -le 0) {
            [System.Windows.Forms.MessageBox]::Show("El tamaño del disco debe ser mayor que cero.", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
            return
        }

        New-VHD -Path "$env:USERPROFILE\H-VMs\$vmName\$diskName.vhdx" -SizeBytes ([int64]$diskSize * 1GB) -Dynamic -Verbose
        Add-VMHardDiskDrive -VMName $vmName -Path "$env:USERPROFILE\H-VMs\$vmName\$diskName.vhdx"
        LoadDisksData $vmName $vmISO
        $form.close()
    })

    # --------------------- Pestaña Disco y ISO ---------------------
    $tabDiskISO = New-Object System.Windows.Forms.TabPage
    $tabDiskISO.Text = "Clonar"
    $tabControl.Controls.Add($tabDiskISO)

    $buttonBrowseDisk = New-Object System.Windows.Forms.Button
    $buttonBrowseDisk.Text = "Examinar"
    $buttonBrowseDisk.Location = New-Object System.Drawing.Point(295, 85)
    $buttonBrowseDisk.Add_Click({
        $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
        $openFileDialog.Filter = "Archivos VHDX (*.vhdx)|*.vhdx"
        $openFileDialog.Title = "Seleccionar Archivo VHDX"
        if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $textBoxClone.Text = $openFileDialog.FileName
        }
    })
    $tabDiskISO.Controls.Add($buttonBrowseDisk)

    $labelDisk = New-Object System.Windows.Forms.Label
    $labelDisk.Text = "Disco:"
    $labelDisk.AutoSize = $true
    $labelDisk.Location = New-Object System.Drawing.Point(20, 90)
    $labelDisk.Size = New-Object System.Drawing.Size(50, 20)
    $tabDiskISO.Controls.Add($labelDisk)

    $textBoxClone = New-Object System.Windows.Forms.TextBox
    $textBoxClone.Location = New-Object System.Drawing.Point(130, 90)
    $textBoxClone.Size = New-Object System.Drawing.Size(150, 20)
    $tabDiskISO.Controls.Add($textBoxClone)

    $nameDisk = New-Object System.Windows.Forms.Label
    $nameDisk.Text = "Nombre:"
    $nameDisk.AutoSize = $true
    $nameDisk.Location = New-Object System.Drawing.Point(20, 60)
    $nameDisk.Size = New-Object System.Drawing.Size(100, 20)
    $tabDiskISO.Controls.Add($nameDisk)

    $textBoxName = New-Object System.Windows.Forms.TextBox
    $textBoxName.Location = New-Object System.Drawing.Point(130, 60)
    $textBoxName.Size = New-Object System.Drawing.Size(150, 20)
    $tabDiskISO.Controls.Add($textBoxName)

    # Botón para clonar disco
    $buttonCloneDisk = New-Object System.Windows.Forms.Button
    $buttonCloneDisk.Location = New-Object System.Drawing.Point(50, 130)
    $buttonCloneDisk.Size = New-Object System.Drawing.Size(300, 30)
    $buttonCloneDisk.Text = "Crear"
    $buttonCloneDisk.Add_Click({
        $vmClonePath = $textBoxClone.Text
        $vmDiskName = $textBoxName.Text
        if ($vmClonePath -and $vmDiskName) {
            Write-Output "Clonando disco: $vmClonePath como $vmDiskName"
            Copy-Item -Path $vmClonePath -Destination "$env:USERPROFILE\H-VMs\$vmName\$vmDiskName.vhdx"
            Add-VMHardDiskDrive -VMName $vmName -Path "$env:USERPROFILE\H-VMs\$vmName\$vmDiskName.vhdx"
        } else {
            [System.Windows.Forms.MessageBox]::Show("Por favor, complete todos los campos.")
        }
    })
    $tabDiskISO.Controls.Add($buttonCloneDisk)

    $form.ShowDialog() | Out-Null
}

function DeleteDisk($SelectedDisk, $vmName, $vmISO) {
    if ($SelectedDisk -eq "$vmName.vhdx") {
        [System.Windows.Forms.MessageBox]::Show("No puedes eliminar el disco principal.", "Error", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Error)
        return
    }
    $confirmation = [System.Windows.Forms.MessageBox]::Show("¿Seguro que quieres eliminar el disco '$SelectedDisk'?", "Confirmar eliminación", [System.Windows.Forms.MessageBoxButtons]::YesNo, [System.Windows.Forms.MessageBoxIcon]::Warning)

    if ($confirmation -eq [System.Windows.Forms.DialogResult]::Yes) {
        $vm = Get-VM -Name $vmName
        $hardDrive = Get-VMHardDiskDrive -VM $vm | Where-Object { $_.Path -eq "$env:USERPROFILE\H-VMs\$vmName\$SelectedDisk" }

        if ($hardDrive) {
            Remove-VMHardDiskDrive -VMName $vmName -ControllerType $hardDrive.ControllerType -ControllerNumber $hardDrive.ControllerNumber -ControllerLocation $hardDrive.ControllerLocation -Confirm:$false
        }

        if ($SelectedDisk -ne "ISO") {
            Remove-Item -Path "$env:USERPROFILE\H-VMs\$vmName\$SelectedDisk" -Force -Confirm:$false
        } else {
            $isoName = [System.IO.Path]::GetFileNameWithoutExtension($vmISO)
            Write-Host "Nombre del archivo ISO: $isoName"
            $dvdDrives = Get-VMDvdDrive -VMName $vmName

            $targetDrive = $dvdDrives | Where-Object { $_.Path -like "*$isoName*" }

            if ($targetDrive) {
                Remove-VMDvdDrive -VMName $vmName -ControllerNumber $targetDrive.ControllerNumber -ControllerLocation $targetDrive.ControllerLocation -Confirm:$false
            } else {
                Write-Host "No se encontró ninguna unidad de DVD virtual con el nombre de archivo ISO '$isoName'."
            }
            Remove-Item -Path "$vmISO" -Force -Confirm:$false
        }

        LoadDisksData $vmName $vmISO
        [System.Windows.Forms.MessageBox]::Show("El disco '$SelectedDisk' ha sido eliminado correctamente.", "Eliminación exitosa", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    }
}

function CreateVM {
    $createForm = New-Object System.Windows.Forms.Form
    $createForm.Text = "Crear VM"
    $createForm.Size = New-Object System.Drawing.Size(400, 300)
    $createForm.StartPosition = "CenterScreen"

    # Crear el control de pestañas
    $tabControl = New-Object System.Windows.Forms.TabControl
    $tabControl.Size = New-Object System.Drawing.Size(360, 200)
    $tabControl.Location = New-Object System.Drawing.Point(10, 10)

    # Pestaña 1: Nombre de la VM
    $tabPage1 = New-Object System.Windows.Forms.TabPage
    $tabPage1.Text = "Nombre"

    $labelName = New-Object System.Windows.Forms.Label
    $labelName.Location = New-Object System.Drawing.Point(30, 30)
    $labelName.Size = New-Object System.Drawing.Size(100, 20)
    $labelName.Text = "Nombre:"
    $tabPage1.Controls.Add($labelName)

    $textBoxName = New-Object System.Windows.Forms.TextBox
    $textBoxName.Location = New-Object System.Drawing.Point(150, 30)
    $textBoxName.Size = New-Object System.Drawing.Size(200, 20)
    $tabPage1.Controls.Add($textBoxName)

    $tabControl.TabPages.Add($tabPage1)

    # Pestaña 2: RAM y Disco
    $tabPage2 = New-Object System.Windows.Forms.TabPage
    $tabPage2.Text = "RAM y Disco"

    $labelDisk = New-Object System.Windows.Forms.Label
    $labelDisk.Location = New-Object System.Drawing.Point(30, 30)
    $labelDisk.Size = New-Object System.Drawing.Size(100, 20)
    $labelDisk.Text = "Disco (GB):"
    $tabPage2.Controls.Add($labelDisk)

    $textBoxDisk = New-Object System.Windows.Forms.TextBox
    $textBoxDisk.Location = New-Object System.Drawing.Point(150, 30)
    $textBoxDisk.Size = New-Object System.Drawing.Size(200, 20)
    $tabPage2.Controls.Add($textBoxDisk)

    $labelRAM = New-Object System.Windows.Forms.Label
    $labelRAM.Location = New-Object System.Drawing.Point(30, 70)
    $labelRAM.Size = New-Object System.Drawing.Size(100, 20)
    $labelRAM.Text = "RAM (MB):"
    $tabPage2.Controls.Add($labelRAM)

    $textBoxRAM = New-Object System.Windows.Forms.TextBox
    $textBoxRAM.Location = New-Object System.Drawing.Point(150, 70)
    $textBoxRAM.Size = New-Object System.Drawing.Size(200, 20)
    $tabPage2.Controls.Add($textBoxRAM)

    $tabControl.TabPages.Add($tabPage2)

    # Pestaña 3: Archivo ISO
    $tabPage3 = New-Object System.Windows.Forms.TabPage
    $tabPage3.Text = "Archivo ISO"

    $labelISO = New-Object System.Windows.Forms.Label
    $labelISO.Location = New-Object System.Drawing.Point(30, 30)
    $labelISO.Size = New-Object System.Drawing.Size(100, 20)
    $labelISO.Text = "Ruta ISO:"
    $tabPage3.Controls.Add($labelISO)

    $textBoxISO = New-Object System.Windows.Forms.TextBox
    $textBoxISO.Location = New-Object System.Drawing.Point(150, 30)
    $textBoxISO.Size = New-Object System.Drawing.Size(200, 20)
    $tabPage3.Controls.Add($textBoxISO)

    $buttonBrowse = New-Object System.Windows.Forms.Button
    $buttonBrowse.Location = New-Object System.Drawing.Point(150, 60)
    $buttonBrowse.Size = New-Object System.Drawing.Size(100, 30)
    $buttonBrowse.Text = "Examinar"
    $buttonBrowse.Add_Click({
        $openFileDialog = New-Object System.Windows.Forms.OpenFileDialog
        $openFileDialog.Filter = "Archivos ISO (*.iso)|*.iso|Todos los archivos (*.*)|*.*"
        $openFileDialog.InitialDirectory = [Environment]::GetFolderPath("Desktop")

        if ($openFileDialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
            $textBoxISO.Text = $openFileDialog.FileName
        }
    })
    $tabPage3.Controls.Add($buttonBrowse)

    $tabControl.TabPages.Add($tabPage3)

    # Pestaña 4: Núcleos de CPU (ComboBox)
    $tabPage4 = New-Object System.Windows.Forms.TabPage
    $tabPage4.Text = "CPU"

    $labelCPU = New-Object System.Windows.Forms.Label
    $labelCPU.Location = New-Object System.Drawing.Point(30, 30)
    $labelCPU.Size = New-Object System.Drawing.Size(100, 20)
    $labelCPU.Text = "CPU Cores:"
    $tabPage4.Controls.Add($labelCPU)

    $comboBoxCPU = New-Object System.Windows.Forms.ComboBox
    $comboBoxCPU.Location = New-Object System.Drawing.Point(150, 30)
    $comboBoxCPU.Size = New-Object System.Drawing.Size(200, 20)
    $comboBoxCPU.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList

    $availableThreads = (Get-WmiObject Win32_Processor).NumberOfLogicalProcessors

    1..$availableThreads | ForEach-Object {
        $comboBoxCPU.Items.Add($_)
    }

    $comboBoxCPU.SelectedIndex = 0

    $tabPage4.Controls.Add($comboBoxCPU)

    $tabControl.TabPages.Add($tabPage4)

    $createForm.Controls.Add($tabControl)

    $buttonCreate = New-Object System.Windows.Forms.Button
    $buttonCreate.Location = New-Object System.Drawing.Point(150, 220)
    $buttonCreate.Size = New-Object System.Drawing.Size(100, 30)
    $buttonCreate.Text = "Crear"
    $buttonCreate.Add_Click({
        $vmName = $textBoxName.Text
        $vmDisk = $textBoxDisk.Text
        $vmRAM = $textBoxRAM.Text
        $vmISO = $textBoxISO.Text
        $vmCPU = $comboBoxCPU.SelectedItem.ToString()

        if (-not (Test-Path "$env:USERPROFILE\H-VMs\$vmName") -and $vmName -and $vmDisk -and $vmRAM -and $vmISO -and $vmCPU) {
            mkdir "$env:USERPROFILE\H-VMs\$vmName" | Out-Null
            mkdir "$env:USERPROFILE\H-VMs\$vmName\vm" | Out-Null
            Write-Output $vmDisk > "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"
            Write-Output $vmRAM >> "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"
            Write-Output $vmISO >> "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"
            Write-Output $vmCPU >> "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"
            [System.Windows.Forms.MessageBox]::Show("VM $vmName creada con $vmDisk GB de disco, $vmRAM MB de RAM, ISO $vmISO y $vmCPU núcleos de CPU.")
            ReloadVMList
            StartVM $vmName
            $createForm.Close()
        } else {
            [System.Windows.Forms.MessageBox]::Show("Ya existe una máquina virtual con el nombre $vmName. Por favor, elige otro nombre.")
        }
    })
    $createForm.Controls.Add($buttonCreate)

    $createForm.Add_Shown({$createForm.Activate()})
    [void]$createForm.ShowDialog()
}

function ReloadVMList {
    $listView.Items.Clear()

    $vmPath = "$env:USERPROFILE\H-VMs"
    if (Test-Path $vmPath) {
        Get-ChildItem -Path $vmPath -Directory | ForEach-Object {
            $vmName = $_.Name

            $vmState = Get-VM -Name $vmName | Select-Object -ExpandProperty State

            $listViewItem = New-Object System.Windows.Forms.ListViewItem($vmName)

            $vmOptionsFile = Join-Path -Path $_.FullName -ChildPath $global:optvm
            if (Test-Path $vmOptionsFile) {
                $vmOptions = Get-Content $vmOptionsFile
                $vmDisk = $vmOptions[0]
                $vmRAM = $vmOptions[1]
                $vmCPU = $vmOptions[3]
                [string] $vmDisk += " GB"
                [string] $vmRAM += " MB"
            } else {
                $vmRAM = "ERROR"
                $vmDisk = "ERROR"
                $vmCPU = "ERROR"
            }

            $listViewItem.SubItems.Add($vmCPU) | Out-Null
            $listViewItem.SubItems.Add($vmRAM) | Out-Null
            $listViewItem.SubItems.Add($vmDisk) | Out-Null

            $listView.Items.Add($listViewItem) | Out-Null

            if ($vmState -eq "Running") {
                $listViewItem.BackColor = [System.Drawing.Color]::Green
            } else {
                $listViewItem.BackColor = [System.Drawing.Color]::Red
            }
        }
    }

    $listView.Add_DoubleClick({
        $selectedItem = $listView.SelectedItems[0]
        if ($selectedItem) {
            ShowOptionsMenu -vmName $selectedItem.Text
        }
    })
}


function StartVM {
    param (
        [string]$vmName
    )

    function IsAdmin {
        $currentUser = [Security.Principal.WindowsIdentity]::GetCurrent()
        $principal = New-Object Security.Principal.WindowsPrincipal($currentUser)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    }

    if (-not (IsAdmin)) {
        Write-Host "Este script debe ejecutarse con permisos de administrador."
        return
    }

    try {
        $hyperVEnabled = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V | Where-Object {$_.State -eq 'Enabled'}
        if (-not $hyperVEnabled) {
            Write-Host "Habilitando Hyper-V..."
            Enable-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V -All -NoRestart

            $hyperVEnabled = Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V | Where-Object {$_.State -eq 'Enabled'}
            if (-not $hyperVEnabled) {
                Write-Host "No se pudo habilitar Hyper-V automáticamente. Asegúrate de tener privilegios de administrador."
                return
            }

            Write-Host "Hyper-V habilitado correctamente. Es posible que necesites reiniciar tu sistema."
            return
        }
    } catch {
        Write-Host "Error al verificar o habilitar Hyper-V: $_"
        return
    }

    try {
        Import-Module Hyper-V -ErrorAction Stop
    } catch {
        Write-Host "Error al importar el módulo de Hyper-V: $_. Asegúrate de que Hyper-V esté instalado correctamente."
        return
    }

    try {
        $vm = Get-VM -Name $vmName -ErrorAction SilentlyContinue
        if (-not $vm) {
            Write-Host "No se encontró una máquina virtual con el nombre '$vmName'. Creando una nueva VM."

            $configFile = "$env:USERPROFILE\H-VMs\$vmName\$global:optvm"

            if (-not (Test-Path -Path $configFile)) {
                Write-Host "No se encontró el archivo de configuración en la ruta '$configFile'."
                return
            }

            $configContent = Get-Content -Path $configFile

            $vmDisk = [int]$configContent[0].Trim() * 1GB
            $vmRAM = [int]$configContent[1].Trim() * 1MB
            [string]$vmISO = [string]$configContent[2].Trim()
            $vmCPU = [int]$configContent[3].Trim()

            if ($vmDisk -lt 3MB) {
                Write-Host "El tamaño del disco especificado es demasiado pequeño. Usando tamaño mínimo de 3MB."
                $vmDisk = 3MB
            }

            if ($vmRAM -lt 32MB) {
                Write-Host "La cantidad de memoria especificada es demasiado pequeña. Usando tamaño mínimo de 32MB."
                $vmRAM = 32MB
            }

            $vhdPath = "$env:USERPROFILE\H-VMs\$vmName\$vmName.vhdx"
            New-VHD -Path $vhdPath -SizeBytes $vmDisk -Dynamic

            New-VM -Name $vmName -MemoryStartupBytes $vmRAM -VHDPath $vhdPath

            Add-VMDvdDrive -VMName $vmName -Path $vmISO

            Set-VMProcessor -VMName $vmName -Count $vmCPU

            Write-Host "VM '$vmName' creada correctamente."
        } else {
            Write-Host "VM '$vmName' encontrada. Iniciando VM..."
        }

        # Limpiar la consola antes de mostrar información
        Clear-Host

        Write-Host "Iniciando VM $vmName..."

        # Iniciar la VM utilizando Start-VM
        Start-VM -VM $vm -ErrorAction Stop

        Write-Host "VM $vmName iniciada correctamente."

        # Abrir la consola de Hyper-V para la VM
        Write-Host "Abriendo la consola de Hyper-V para la VM '$vmName'..."

        ReloadVMList

        $vmConnectPath = Join-Path -Path $env:SystemRoot -ChildPath 'System32\vmconnect.exe'
        if (Test-Path $vmConnectPath) {
            Start-Process -FilePath $vmConnectPath -ArgumentList "localhost", $vmName
        } else {
            Write-Host "No se encontró vmconnect.exe en la ruta esperada."
        }

    } catch {
        Write-Host "Error al iniciar la VM $vmName : $_"
    }
}

function SettingsMenu {
    $form = New-Object System.Windows.Forms.Form
    $form.Text = "Opciones"
    $form.Width = 600
    $form.Height = 400
    $form.StartPosition = "CenterScreen"

    $tabControl = New-Object System.Windows.Forms.TabControl
    $tabControl.Dock = "Fill"
    $form.Controls.Add($tabControl)

    # --------------------- Pestaña General ---------------------
    $tabGeneral = New-Object System.Windows.Forms.TabPage
    $tabGeneral.Text = "General"
    $tabControl.Controls.Add($tabGeneral)

    $labelName = New-Object System.Windows.Forms.Label
    $labelName.Text = "Idioma:"
    $labelName.AutoSize = $true
    $labelName.Location = New-Object System.Drawing.Point(10, 10)
    $tabGeneral.Controls.Add($labelName)

    $comboLang = New-Object System.Windows.Forms.ComboBox
    $comboLang.Location = New-Object System.Drawing.Point(60, 9)
    $comboLang.Size = New-Object System.Drawing.Size(200, 20)
    $comboLang.DropDownStyle = [System.Windows.Forms.ComboBoxStyle]::DropDownList

    $comboLang.Items.Add("en")
    $comboLang.Items.Add("es")

    if ($global:lang -eq "en") {
        $comboLang.SelectedIndex = 0
    } elseif ($global:lang -eq "es") {
        $comboLang.SelectedIndex = 1
    } else {
        $comboLang.SelectedIndex = 0
    }
    
    $tabGeneral.Controls.Add($comboLang)

    $buttonName = New-Object System.Windows.Forms.Button
    $buttonName.Text = "Guardar"
    $buttonName.Location = New-Object System.Drawing.Point(280, 7)
    $buttonName.Add_Click({
        $global:lang = $comboLang.SelectedItem
        Write-Output $global:lang > $env:USERPROFILE\$global:opt
        $form.close()
        [System.Windows.Forms.MessageBox]::Show("Idioma seleccionado: $global:lang", "Información", [System.Windows.Forms.MessageBoxButtons]::OK, [System.Windows.Forms.MessageBoxIcon]::Information)
    })
    $tabGeneral.Controls.Add($buttonName)

    $form.ShowDialog() | Out-Null
}

function Home {
    Clear-Host

    $form = New-Object System.Windows.Forms.Form
    $form.Text = "H-VMs"
    $form.Size = New-Object System.Drawing.Size(600, 400)
    $form.StartPosition = "CenterScreen"

    $panelLeft = New-Object System.Windows.Forms.Panel
    $panelLeft.Size = New-Object System.Drawing.Size(300, 360)
    $panelLeft.Location = New-Object System.Drawing.Point(0, 0)
    $panelLeft.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

    $listView = New-Object System.Windows.Forms.ListView
    $listView.Location = New-Object System.Drawing.Point(10, 10)
    $listView.Size = New-Object System.Drawing.Size(280, 340)
    $listView.View = [System.Windows.Forms.View]::Details
    $listView.FullRowSelect = $true
    $listView.GridLines = $true

    $listView.Columns.Add("VM", 100)
    $listView.Columns.Add("CPU", 50)
    $listView.Columns.Add("RAM", 66)
    $listView.Columns.Add("Disco", 60)

    ReloadVMList
    
    $panelLeft.Controls.Add($listView)
    $form.Controls.Add($panelLeft)

    $panelRight = New-Object System.Windows.Forms.Panel
    $panelRight.Size = New-Object System.Drawing.Size(290, 360)
    $panelRight.Location = New-Object System.Drawing.Point(310, 0)
    $panelRight.BorderStyle = [System.Windows.Forms.BorderStyle]::FixedSingle

    $buttonReload = New-Object System.Windows.Forms.Button
    $buttonReload.Location = New-Object System.Drawing.Point(40, 10)
    $buttonReload.Size = New-Object System.Drawing.Size(25, 25)
    $buttonReload.Text = [char]0x21BB
    $buttonReload.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonReload.ForeColor = 'Blue'
    $buttonReload.Add_Click({
        ReloadVMList
    })

    $panelRight.Controls.Add($buttonReload)

    $buttonSettings = New-Object System.Windows.Forms.Button
    $buttonSettings.Location = New-Object System.Drawing.Point(205, 10)
    $buttonSettings.Size = New-Object System.Drawing.Size(25, 25)
    $buttonSettings.Text = [char]0x2699
    $buttonSettings.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonSettings.ForeColor = 'Gray'
    $buttonSettings.Add_Click({
        SettingsMenu
    })

    $panelRight.Controls.Add($buttonSettings)

    $buttonCreateVM = New-Object System.Windows.Forms.Button
    $buttonCreateVM.Location = New-Object System.Drawing.Point(10, 10)
    $buttonCreateVM.Size = New-Object System.Drawing.Size(25, 25)
    $buttonCreateVM.Text = [char]0x271A
    $buttonCreateVM.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonCreateVM.ForeColor = 'Green'
    $buttonCreateVM.Add_Click({
        CreateVM
    })

    $panelRight.Controls.Add($buttonCreateVM)

    $buttonExit = New-Object System.Windows.Forms.Button
    $buttonExit.Location = New-Object System.Drawing.Point(235, 10)
    $buttonExit.Size = New-Object System.Drawing.Size(25, 25)
    $buttonExit.Text = [char]0x274C
    $buttonExit.Font = New-Object System.Drawing.Font("Arial", 14)
    $buttonExit.ForeColor = 'Red'
    $buttonExit.Add_Click({
        $form.Close()
    })

    $panelRight.Controls.Add($buttonExit)

    $form.Controls.Add($panelRight)

    $form.Add_Shown({$form.Activate()})

    [void]$form.ShowDialog()
}

Home
    