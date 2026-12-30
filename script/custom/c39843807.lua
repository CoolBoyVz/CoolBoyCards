--Return of the Skull Servants
local s,id=GetID()
local CARD_SKULL_SERVANT=32274490
local CARD_KING_OF_SKULL_SERVANTS=36021814

function s.initial_effect(c)
	--Effect 1: When a Spell/Trap Card, or monster effect, is activated while you control 1 "King of the Skull Servants"
	--or a monster Special Summoned from the Extra Deck that mentions "Skull Servant":
	--Negate the activation, and if you do, banish that card, then, if it was a Monster Card,
	--your monster gains ATK equal to the Level/Rank of the banished monster x 200.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_NEGATE|CATEGORY_REMOVE|CATEGORY_ATKCHANGE)
	e1:SetType(EFFECT_TYPE_ACTIVATE)
	e1:SetCode(EVENT_CHAINING)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.condition)
	e1:SetTarget(s.target)
	e1:SetOperation(s.activate)
	c:RegisterEffect(e1)
	--Effect 2: If this card is sent to the GY from the Deck by a card effect:
	--You can Set this card to your field.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_TO_GRAVE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.setcon)
	e2:SetTarget(s.settg)
	e2:SetOperation(s.setop)
	c:RegisterEffect(e2)
end
s.listed_names={CARD_SKULL_SERVANT,CARD_KING_OF_SKULL_SERVANTS}

--Filter for "King of the Skull Servants" or a monster Special Summoned from the Extra Deck that mentions "Skull Servant"
function s.cfilter(c)
	return c:IsFaceup() and (c:IsCode(CARD_KING_OF_SKULL_SERVANTS)
		or (c:IsSummonLocation(LOCATION_EXTRA) and c.ListsCode and c:ListsCode(CARD_SKULL_SERVANT)))
end
function s.condition(e,tp,eg,ep,ev,re,r,rp)
	if not Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) then return false end
	return (re:IsActiveType(TYPE_MONSTER) or re:IsHasType(EFFECT_TYPE_ACTIVATE)) and Duel.IsChainNegatable(ev)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk)
	local rc=re:GetHandler()
	local relation=rc:IsRelateToEffect(re)
	if chk==0 then return rc:IsAbleToRemove(tp) or (not relation and Duel.IsPlayerCanRemove(tp)) end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	if relation then
		Duel.SetOperationInfo(0,CATEGORY_REMOVE,eg,1,0,0)
	end
end
function s.activate(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.NegateActivation(ev) and rc:IsRelateToEffect(re) and Duel.Remove(eg,POS_FACEUP,REASON_EFFECT)>0 then
		--If it was a Monster Card, choose 1 of your qualifying monsters to gain ATK = Level/Rank * 200
		if rc:IsType(TYPE_MONSTER) and (rc:GetLevel()>0 or rc:GetRank()>0) then
			local lv=rc:GetLevel()>0 and rc:GetLevel() or rc:GetRank()
			local atk=lv*200
			if atk>0 and Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,nil) then
				Duel.BreakEffect()
				Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
				local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_MZONE,0,1,1,nil)
				local tc=g:GetFirst()
				if tc then
					Duel.HintSelection(g)
					local e1=Effect.CreateEffect(e:GetHandler())
					e1:SetType(EFFECT_TYPE_SINGLE)
					e1:SetCode(EFFECT_UPDATE_ATTACK)
					e1:SetValue(atk)
					e1:SetReset(RESET_EVENT|RESETS_STANDARD)
					tc:RegisterEffect(e1)
				end
			end
		end
	end
end

--Effect 2: Sent to the GY from the Deck by a card effect -> Set this card to your field
function s.setcon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	return c:IsPreviousLocation(LOCATION_DECK) and (r&REASON_EFFECT)~=0
end
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsSSetable() end
	Duel.SetOperationInfo(0,CATEGORY_LEAVE_GRAVE,e:GetHandler(),1,0,0)
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsSSetable() then
		Duel.SSet(tp,c)
	end
end