--Undeadiva of the Dancing World
local s,id=GetID()

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon: 1 Tuner + 1+ non-Tuner monsters
	if Synchro and Synchro.AddProcedure then
		Synchro.AddProcedure(c,nil,1,1,Synchro.NonTuner(nil),1,99)
	else
		aux.AddSynchroProcedure(c,nil,aux.NonTuner(nil),1)
	end
	--Effect 1: Up to twice per turn, when an attack is declared involving a Zombie monster you control:
	--You can change an opponent's monster's battle position
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_POSITION)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_ATTACK_ANNOUNCE)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(2)
	e1:SetCondition(s.poscon)
	e1:SetTarget(s.postg)
	e1:SetOperation(s.posop)
	c:RegisterEffect(e1)
	--Effect 2: If this card destroys an opponent's monster by battle and sends it to the GY:
	--Your opponent cannot activate monster effects from their GY during their next turn
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e2:SetCode(EVENT_BATTLE_DESTROYING)
	e2:SetCondition(aux.bdogcon)
	e2:SetOperation(s.acop)
	c:RegisterEffect(e2)
end

--Effect 1: Attack declared involving a Zombie monster you control
function s.poscon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if a and a:IsControler(tp) and a:IsFaceup() and a:IsRace(RACE_ZOMBIE) then return true end
	if d and d:IsControler(tp) and d:IsFaceup() and d:IsRace(RACE_ZOMBIE) then return true end
	return false
end
function s.posfilter(c)
	return c:IsCanChangePosition()
end
function s.postg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.posfilter,tp,0,LOCATION_MZONE,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_POSITION,nil,1,1-tp,LOCATION_MZONE)
end
function s.posop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_POSCHANGE)
	local g=Duel.SelectMatchingCard(tp,s.posfilter,tp,0,LOCATION_MZONE,1,1,nil)
	if #g>0 then
		Duel.HintSelection(g)
		Duel.ChangePosition(g,POS_FACEUP_DEFENSE,POS_FACEDOWN_DEFENSE,POS_FACEUP_ATTACK,POS_FACEUP_ATTACK)
	end
end

--Effect 2: Opponent cannot activate monster effects in their GY during their next turn
function s.acop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_ACTIVATE)
	e1:SetTargetRange(0,1)
	e1:SetValue(s.aclimit)
	if Duel.GetTurnPlayer()==1-tp then
		e1:SetCondition(s.lockcon)
		e1:SetLabel(Duel.GetTurnCount())
		e1:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN,2)
	else
		e1:SetReset(RESET_PHASE|PHASE_END|RESET_OPPO_TURN,1)
	end
	Duel.RegisterEffect(e1,tp)
end
function s.lockcon(e)
	return Duel.GetTurnCount()~=e:GetLabel()
end
function s.aclimit(e,re,tp)
	return re:IsActiveType(TYPE_MONSTER) and re:GetActivateLocation()==LOCATION_GRAVE
end