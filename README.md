<a id="readme-top"></a>

<p align="center">
<a href="https://github.com/JMF-Alex/H-VMs/graphs/contributors"><img src="https://img.shields.io/github/contributors/JMF-Alex/H-VMs?style=for-the-badge" alt="Contributors"></a>
<a href="https://github.com/JMF-Alex/H-VMs/network/members"><img src="https://img.shields.io/github/forks/JMF-Alex/H-VMs?style=for-the-badge" alt="Forks"></a>
<a href="https://github.com/JMF-Alex/H-VMs/stargazers"><img src="https://img.shields.io/github/stars/JMF-Alex/H-VMs?style=for-the-badge" alt="Stargazers"></a>
<a href="https://github.com/JMF-Alex/H-VMs/issues"><img src="https://img.shields.io/github/issues/JMF-Alex/H-VMs?style=for-the-badge" alt="Issues"></a>
<a href="https://github.com/JMF-Alex/H-VMs/blob/main/LICENSE"><img src="https://img.shields.io/github/license/JMF-Alex/H-VMs?style=for-the-badge" alt="License"></a>
</p>

<p align="center">
<a href="https://learn.microsoft.com/en-us/powershell/"><img src="https://img.shields.io/badge/PowerShell-5391FE?style=for-the-badge&logo=powershell&logoColor=white" alt="PowerShell"></a>
<a href="https://learn.microsoft.com/en-us/windows/winforms/"><img src="https://img.shields.io/badge/Windows_Forms-0078D4?style=for-the-badge&logo=windows&logoColor=white" alt="Windows Forms"></a>
<a href="https://learn.microsoft.com/en-us/virtualization/hyper-v-on-windows/"><img src="https://img.shields.io/badge/Hyper--V-00ADEF?style=for-the-badge&logo=windows11&logoColor=white" alt="Hyper-V"></a>
<a href="#"><img src="https://img.shields.io/badge/Size-<1MB-green?style=for-the-badge" alt="Size"></a>
</p>

## Table of Contents  
1. [About The Project](#about-the-project)  
2. [Built With](#built-with)  
3. [Getting Started](#getting-started)  
  * [Prerequisites](#prerequisites)  
  * [Installation](#installation)  
4. [Usage](#usage)  
6. [Contributing](#contributing)  
7. [License](#license)  
8. [Acknowledgments](#acknowledgments)

## About the Project  
**H-VMs** is a powerful PowerShell tool designed to create and manage virtual machines in **Hyper-V** using a **modern Windows Forms GUI**.  
It provides an intuitive interface for users who prefer a visual approach instead of using complex CLI commands.

### Features  
- Create new virtual machines quickly  
- Edit existing VM configurations  
- Configure CPU, RAM, and disk options  
- Start, stop, and delete VMs easily  
- Integrated Hyper-V management through PowerShell  
- User-friendly Windows Forms interface  
- Lightweight and portable script (no installation required)

## Built With  
This project was developed using:  
- **PowerShell** (Core scripting language)  
- **Windows Forms (WinForms)** for GUI  
- **Hyper-V PowerShell Module** for virtualization management  

Repository: [github.com/JMF-Alex/H-VMs](https://github.com/JMF-Alex/H-VMs)

## Getting Started  

### Prerequisites  
Before using **H-VMs**, make sure you have:
- **Windows 10/11 Pro or Server**  
- **Hyper-V feature enabled**  
- **PowerShell 5.1+ or PowerShell 7+**  

You can check if Hyper-V is installed by running:  
```Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All```

### Installation  
1. Clone the repository:  
```git clone https://github.com/JMF-Alex/H-VMs.git```
2. Enter the project directory:  
```cd H-VMs```
3. Run the main script as Administrator:  
```powershell -ExecutionPolicy Bypass -File .\H-VMs.ps1```

That’s it — the GUI will open automatically.

## Usage  
1. Launch the script  
2. Use the interface to:  
   - Create or modify virtual machines  
   - Adjust CPU, RAM, and storage  
   - Manage snapshots and power states  
3. Save configurations or apply them instantly to Hyper-V

## Contributing  
Contributions are welcome!  
1. Fork the repository  
2. Create a new branch (`git checkout -b feature/MyFeature`)  
3. Commit your changes (`git commit -m "Add new feature"`)  
4. Push to your branch (`git push origin feature/MyFeature`)  
5. Open a Pull Request  

## License  
Distributed under the MIT License.  
See the [`LICENSE`](LICENSE) file for more information.

## Acknowledgments  
- Base template inspired by [Othneil Drew’s Best-README-Template](https://github.com/othneildrew/Best-README-Template)  
- Windows Forms GUI implementation inspired by modern PowerShell tools  
- Uses Microsoft Hyper-V PowerShell Module  
- Developed by [JMF-Alex](https://github.com/JMF-Alex)
