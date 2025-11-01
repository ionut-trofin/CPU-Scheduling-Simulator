#!/bin/bash
clear
echo "Acesta este un simulator de CPU scheduling care foloseste metoda Round Robin si First Come Fi>
echo -n "Introduceti numarul de procese: "
read nr #cerem utilizatroului sa introudca nr de procese
if [ $nr -lt 1  ]
then
        echo "Nr invalid de procese. IESIRE IMINENTA!"
        exit 1
fi
#stocam id procese in vectori
numeproc=()
burst=() #vector pentru timpul de exec

#vectori folositi in timpul simularii
ordineCPU=() #vector  pt evidenta ordinii in care a fost alocat procesul
wait=() #vectorr pentru stocarea timpilor de asteptare
finish=() #vector in care punem timpul de finalizare
timpiramasi=() #timpi ramasi pt roundrobin
queue=() #vector pt iitializarea cozii de procese (roundrobin)

timer=0 #variabila pt cronometrul global al proceselor
#bucla pentru stocat id in vectori
for((i=1; i<=nr; i++))
do
        echo -n "Numele Procesului $i: "
        read n
        numeproc+=( "$n" )
        echo -n "Timp de executie/Burst pt procesul $i: "
        while true
        do
                read b
                if [[ "$b" =~ ^[0-9]+(\.[0-9]+)?$ ]] #adaugam un regex pt validarea numerelor
                then
                        burst+=( "$b" ) #stocam date in vectorii de id
                        break #iesim daca e valid
                else
                        echo "Trebuie sa introduceti un NUMAR!"
                fi
        done
done
echo "Alegeti metoda de simulare CPU scheduling(fcfs-1/rr-2): "
read metoda
#folosim case sa alegem metoda
case "$metoda" in
fcfs|FCFS|1|fcfs-1)
        echo "Ati ales simularea First Come First Served"
        for poz in ${!numeproc[@]} #returnam pozitiile numelor din numeprocs
        do
                wait[$poz]=$timer #setam  timpul de asteptare la 0
                finish[$poz]=$(( timer + burst[poz] )) #calculam timpul de finalizare
                timer=${finish[poz]} #timerul devine egal cu timpul de finalizare al procesului rulat
                ordineCPU+=( ${numeproc[poz]} ) #adaugam procesul in oridnea de executie
        done
        ;;
rr|2)
        echo "Ati ales simularea Round Robin cu cuanta fixa de unitati"
        echo -n "Introduceti cuanta fixa de secunde: "
        while  true
        do
                read q
                        if [[ "$q" =~ ^[0-9]+(\.[0-9]+)?$ ]] #adaugam un regex pt asigurarea de secunde
                        then
                                break #iesim daca e valid
                        else
                                echo  "Trebuie sa introduceti un NUMAR valid de secunde pt cuanta!"
                                echo -n "Introduceti cuanta fixa de SECUNDE(numar): "
                        fi
        done
        for poz in "${!numeproc[@]}" #iteram prin pozitiile proceselor
        do
                timpiramasi[$poz]=${burst[poz]} #setam timpul ramas de exec la timpul de burst
                wait[$poz]=0 #setam timpul de asteptare la 0
        done
        for ((i=0; i<nr; i++))
        do
                queue+=( "$i" ) #adaugam indexul porcesului in vectorul queue
        done
        while (( ${#queue[@]} )) #cat timp mai sunt procese de rulat
        do
                x=${queue[0]} #extragem primul proces din coada
                queue=( "${queue[@]:1}" ) #eliminam primul element si continuam coada

                if ((timpiramasi[x] > q )) #daca timpul ramas de exec pt proc curent > cuanta
                then
                        time_slice=$q #procesul va rula pt o durata de timeslice egala cu cuanta
                        timpiramasi[x]=$(( timpiramasi[x] - q )) #reducem timpul ramas cu cuanta
                else
                        time_slice=${timpiramasi[x]} #procesul ruleaza pt un timeslice=timpramas
                        timpiramasi[x]=0 #actualizam timpul de rulat ramas dupa exec finalizata
                fi
                echo ""
                echo "========================================================================"
                echo "Procesul ${numeproc[x]} a rulat timp de $time_slice secunde in acest run, au >

                ordineCPU+=( "${numeproc[x]}" ) #adaugam numeleprocesului in vecorul de evidenta
                timer=$(( timer + time_slice )) #actualizam timerul pt. evidenta timpului din sim

                if (( timpiramasi[x] > 0 ))
                then
                        queue+=( "$x" ) #daca proc curent mai are de exec il introd la sf cozii
                else
                        finish[$x]=$timer #timp de finalizare este setat  la val cur a timerului
                        wait[$x]=$(( finish[x] - burst[x] )) #se calc timpul de asteptare pt pr X
                fi
        done
        ;;
*)
        echo "Optiune invalida, la urmatoarea rulare alegeti fcfs/id:1 sau rr/id:2"
        exit 1
        ;;
esac
#afisam rezultate
echo "REZULTATE FINALE SIMULARE"
echo "-------------------------"
echo "Ordinea alocarii: ${ordineCPU[@]}"
echo
printf "%-10s |%10s |%10s |\n" "Proces" "Asteptare" "Final"
echo "-----------|-----------|-----------|"
for poz in "${!numeproc[@]}"
do
        printf "%-10s | %-10d| %-10d|\n" "${numeproc[poz]}" "${wait[poz]}" "${finish[poz]}"
done

